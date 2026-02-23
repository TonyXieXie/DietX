use axum::{extract::Path, extract::Query, extract::State, Extension, Json};

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::{Message, Session, SessionDetail, UserQuery},
    state::AppState,
};

pub async fn list_sessions(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Query(query): Query<UserQuery>,
) -> Result<Json<Vec<Session>>, AppError> {
    if query.user_id != user.user_id {
        return Err(AppError::Forbidden("user_id mismatch".to_string()));
    }

    let sessions = sqlx::query_as::<_, Session>(
        "SELECT id, user_id, title, created_at
         FROM sessions
         WHERE user_id = ?
           AND deleted_at IS NULL
         ORDER BY updated_at DESC
         LIMIT 200",
    )
    .bind(&user.user_id)
    .fetch_all(&state.db)
    .await?;

    Ok(Json(sessions))
}

pub async fn get_session(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Path(session_id): Path<String>,
) -> Result<Json<SessionDetail>, AppError> {
    let session = sqlx::query_as::<_, Session>(
        "SELECT id, user_id, title, created_at
         FROM sessions
         WHERE id = ? AND user_id = ? AND deleted_at IS NULL",
    )
    .bind(&session_id)
    .bind(&user.user_id)
    .fetch_optional(&state.db)
    .await?
    .ok_or_else(|| AppError::NotFound("session not found".to_string()))?;

    let messages = sqlx::query_as::<_, Message>(
        "SELECT id, session_id, role, content, created_at
         FROM messages
         WHERE session_id = ?
         ORDER BY created_at ASC",
    )
    .bind(&session_id)
    .fetch_all(&state.db)
    .await?;

    Ok(Json(SessionDetail { session, messages }))
}
