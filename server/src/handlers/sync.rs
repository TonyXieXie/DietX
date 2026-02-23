use axum::{extract::State, Extension, Json};
use sqlx::Row;
use std::collections::HashMap;

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::{SyncDomainPayload, SyncPullRequest, SyncPullResponse, SyncPushRequest},
    state::AppState,
    time::{normalize_rfc3339, now_rfc3339},
};

pub async fn sync_pull(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Json(req): Json<SyncPullRequest>,
) -> Result<Json<SyncPullResponse>, AppError> {
    if req.domains.is_empty() {
        return Err(AppError::BadRequest("domains is required".to_string()));
    }

    let since = match req.since.as_deref() {
        Some(value) => normalize_rfc3339(value)?,
        None => "1970-01-01T00:00:00.000Z".to_string(),
    };
    let mut domains = HashMap::new();

    for domain in req.domains {
        match domain.as_str() {
            "food_entries" => {
                let rows = sqlx::query(
                    r#"
                    SELECT id, name, calories, protein, carbs, fat, eaten_at, updated_at
                    FROM food_entries
                    WHERE user_id = ?
                      AND deleted_at IS NULL
                      AND updated_at > ?
                    ORDER BY updated_at ASC
                    LIMIT 500
                    "#,
                )
                .bind(&user.user_id)
                .bind(&since)
                .fetch_all(&state.db)
                .await?;

                let items = rows
                    .into_iter()
                    .map(|row| {
                        serde_json::json!({
                            "id": row.get::<String, _>("id"),
                            "name": row.get::<String, _>("name"),
                            "calories": row.get::<i64, _>("calories"),
                            "protein": row.get::<Option<i64>, _>("protein"),
                            "carbs": row.get::<Option<i64>, _>("carbs"),
                            "fat": row.get::<Option<i64>, _>("fat"),
                            "eaten_at": row.get::<String, _>("eaten_at"),
                            "updated_at": row.get::<String, _>("updated_at"),
                        })
                    })
                    .collect::<Vec<_>>();

                let deleted_rows = sqlx::query(
                    r#"
                    SELECT id FROM food_entries
                    WHERE user_id = ?
                      AND deleted_at IS NOT NULL
                      AND deleted_at > ?
                    "#,
                )
                .bind(&user.user_id)
                .bind(&since)
                .fetch_all(&state.db)
                .await?;

                let deleted = deleted_rows
                    .into_iter()
                    .map(|row| row.get::<String, _>("id"))
                    .collect::<Vec<_>>();

                domains.insert(
                    domain,
                    SyncDomainPayload {
                        items,
                        deleted,
                    },
                );
            }
            "sessions" => {
                let rows = sqlx::query(
                    r#"
                    SELECT id, title, created_at, updated_at
                    FROM sessions
                    WHERE user_id = ?
                      AND deleted_at IS NULL
                      AND updated_at > ?
                    ORDER BY updated_at ASC
                    LIMIT 500
                    "#,
                )
                .bind(&user.user_id)
                .bind(&since)
                .fetch_all(&state.db)
                .await?;

                let items = rows
                    .into_iter()
                    .map(|row| {
                        serde_json::json!({
                            "id": row.get::<String, _>("id"),
                            "title": row.get::<Option<String>, _>("title"),
                            "created_at": row.get::<String, _>("created_at"),
                            "updated_at": row.get::<String, _>("updated_at"),
                        })
                    })
                    .collect::<Vec<_>>();

                let deleted_rows = sqlx::query(
                    r#"
                    SELECT id FROM sessions
                    WHERE user_id = ?
                      AND deleted_at IS NOT NULL
                      AND deleted_at > ?
                    "#,
                )
                .bind(&user.user_id)
                .bind(&since)
                .fetch_all(&state.db)
                .await?;

                let deleted = deleted_rows
                    .into_iter()
                    .map(|row| row.get::<String, _>("id"))
                    .collect::<Vec<_>>();

                domains.insert(
                    domain,
                    SyncDomainPayload {
                        items,
                        deleted,
                    },
                );
            }
            _ => {
                return Err(AppError::BadRequest(format!(
                    "unsupported domain: {}",
                    domain
                )));
            }
        }
    }

    Ok(Json(SyncPullResponse {
        domains,
        next_since: now_rfc3339(),
    }))
}

pub async fn sync_push(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Json(req): Json<SyncPushRequest>,
) -> Result<Json<HashMap<&'static str, &'static str>>, AppError> {
    if req.domains.is_empty() {
        return Err(AppError::BadRequest("domains is required".to_string()));
    }

    let now = now_rfc3339();
    let mut tx = state.db.begin().await?;
    for (domain, payload) in req.domains {
        match domain.as_str() {
            "food_entries" => {
                for item in payload.upserts {
                    let id = item
                        .get("id")
                        .and_then(|v| v.as_str())
                        .ok_or_else(|| AppError::BadRequest("food_entries.id is required".to_string()))?;
                    let name = item
                        .get("name")
                        .and_then(|v| v.as_str())
                        .ok_or_else(|| AppError::BadRequest("food_entries.name is required".to_string()))?;
                    let calories = item
                        .get("calories")
                        .and_then(|v| v.as_i64())
                        .ok_or_else(|| {
                            AppError::BadRequest("food_entries.calories is required".to_string())
                        })?;
                    let protein = item.get("protein").and_then(|v| v.as_i64());
                    let carbs = item.get("carbs").and_then(|v| v.as_i64());
                    let fat = item.get("fat").and_then(|v| v.as_i64());
                    let eaten_at = match item.get("eaten_at").and_then(|v| v.as_str()) {
                        Some(value) => normalize_rfc3339(value)?,
                        None => now.clone(),
                    };
                    let updated_at = match item.get("updated_at").and_then(|v| v.as_str()) {
                        Some(value) => normalize_rfc3339(value)?,
                        None => now.clone(),
                    };

                    sqlx::query(
                        r#"
                        INSERT INTO food_entries
                          (id, user_id, name, calories, protein, carbs, fat, eaten_at, created_at, updated_at, deleted_at)
                        VALUES
                          (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NULL)
                        ON CONFLICT(id) DO UPDATE SET
                          name = excluded.name,
                          calories = excluded.calories,
                          protein = excluded.protein,
                          carbs = excluded.carbs,
                          fat = excluded.fat,
                          eaten_at = excluded.eaten_at,
                          updated_at = excluded.updated_at,
                          deleted_at = NULL
                        WHERE food_entries.user_id = excluded.user_id
                        "#,
                    )
                    .bind(id)
                    .bind(&user.user_id)
                    .bind(name)
                    .bind(calories)
                    .bind(protein)
                    .bind(carbs)
                    .bind(fat)
                    .bind(eaten_at)
                    .bind(now.clone())
                    .bind(updated_at)
                    .execute(&mut *tx)
                    .await?;
                }

                for id in payload.deletes {
                    sqlx::query(
                        "UPDATE food_entries SET deleted_at = ?, updated_at = ?
                         WHERE id = ? AND user_id = ?",
                    )
                    .bind(now.clone())
                    .bind(now.clone())
                    .bind(id)
                    .bind(&user.user_id)
                    .execute(&mut *tx)
                    .await?;
                }
            }
            "sessions" => {
                for item in payload.upserts {
                    let id = item
                        .get("id")
                        .and_then(|v| v.as_str())
                        .ok_or_else(|| AppError::BadRequest("sessions.id is required".to_string()))?;
                    let title = item.get("title").and_then(|v| v.as_str());
                    let created_at = match item.get("created_at").and_then(|v| v.as_str()) {
                        Some(value) => normalize_rfc3339(value)?,
                        None => now.clone(),
                    };
                    let updated_at = match item.get("updated_at").and_then(|v| v.as_str()) {
                        Some(value) => normalize_rfc3339(value)?,
                        None => now.clone(),
                    };

                    sqlx::query(
                        r#"
                        INSERT INTO sessions (id, user_id, title, created_at, updated_at, deleted_at)
                        VALUES (?, ?, ?, ?, ?, NULL)
                        ON CONFLICT(id) DO UPDATE SET
                          title = excluded.title,
                          updated_at = excluded.updated_at,
                          deleted_at = NULL
                        WHERE sessions.user_id = excluded.user_id
                        "#,
                    )
                    .bind(id)
                    .bind(&user.user_id)
                    .bind(title)
                    .bind(created_at)
                    .bind(updated_at)
                    .execute(&mut *tx)
                    .await?;
                }

                for id in payload.deletes {
                    sqlx::query(
                        "UPDATE sessions SET deleted_at = ?, updated_at = ?
                         WHERE id = ? AND user_id = ?",
                    )
                    .bind(now.clone())
                    .bind(now.clone())
                    .bind(id)
                    .bind(&user.user_id)
                    .execute(&mut *tx)
                    .await?;
                }
            }
            _ => {
                return Err(AppError::BadRequest(format!(
                    "unsupported domain: {}",
                    domain
                )));
            }
        }
    }
    tx.commit().await?;

    let response = HashMap::from([("status", "ok")]);
    Ok(Json(response))
}
