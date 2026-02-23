use axum::{extract::State, Extension, Json};

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::EntitlementsResponse,
    state::AppState,
};

pub async fn entitlements(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
) -> Result<Json<EntitlementsResponse>, AppError> {
    let rows: Vec<(String,)> = sqlx::query_as(
        "SELECT e.code
         FROM entitlements e
         JOIN user_entitlements ue ON ue.entitlement_id = e.id
         WHERE ue.user_id = ?
           AND (ue.expires_at IS NULL OR ue.expires_at > datetime('now'))",
    )
    .bind(&user.user_id)
    .fetch_all(&state.db)
    .await?;

    Ok(Json(EntitlementsResponse {
        entitlements: rows.into_iter().map(|(code,)| code).collect(),
    }))
}
