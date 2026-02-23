use axum::{extract::Query, extract::State, Extension, Json};
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::{FoodEntry, FoodEntryInput, UserQuery},
    state::AppState,
    time::{normalize_rfc3339, now_rfc3339},
};

pub async fn create_food_entry(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Json(input): Json<FoodEntryInput>,
) -> Result<Json<FoodEntry>, AppError> {
    if input.name.trim().is_empty() {
        return Err(AppError::BadRequest("name is required".to_string()));
    }

    if let Some(user_id) = input.user_id.as_deref() {
        if user_id != user.user_id {
            return Err(AppError::Forbidden("user_id mismatch".to_string()));
        }
    }

    let now = now_rfc3339();
    let eaten_at = match input.eaten_at.as_deref() {
        Some(value) => normalize_rfc3339(value)?,
        None => now.clone(),
    };

    let id = Uuid::new_v4().to_string();
    sqlx::query(
        "INSERT INTO food_entries
           (id, user_id, name, calories, protein, carbs, fat, eaten_at, created_at, updated_at, deleted_at)
         VALUES
           (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NULL)",
    )
    .bind(&id)
    .bind(&user.user_id)
    .bind(&input.name)
    .bind(input.calories)
    .bind(input.protein)
    .bind(input.carbs)
    .bind(input.fat)
    .bind(eaten_at)
    .bind(now.clone())
    .bind(now)
    .execute(&state.db)
    .await?;

    let entry = sqlx::query_as::<_, FoodEntry>(
        "SELECT id, user_id, name, calories, protein, carbs, fat, eaten_at
         FROM food_entries
         WHERE id = ?",
    )
    .bind(&id)
    .fetch_one(&state.db)
    .await?;

    Ok(Json(entry))
}

pub async fn list_food_entries(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Query(query): Query<UserQuery>,
) -> Result<Json<Vec<FoodEntry>>, AppError> {
    if query.user_id != user.user_id {
        return Err(AppError::Forbidden("user_id mismatch".to_string()));
    }

    let entries = sqlx::query_as::<_, FoodEntry>(
        "SELECT id, user_id, name, calories, protein, carbs, fat, eaten_at
         FROM food_entries
         WHERE user_id = ?
           AND deleted_at IS NULL
         ORDER BY eaten_at DESC
         LIMIT 200",
    )
    .bind(&user.user_id)
    .fetch_all(&state.db)
    .await?;

    Ok(Json(entries))
}
