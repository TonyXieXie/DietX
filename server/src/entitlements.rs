use axum::{
    body::Body,
    extract::State,
    http::Request,
    middleware::Next,
    response::Response,
};

use crate::{auth::AuthUser, errors::AppError, state::AppState};

#[derive(Clone)]
pub struct EntitlementState {
    pub app: AppState,
    pub code: &'static str,
}

pub async fn entitlement_middleware(
    State(state): State<EntitlementState>,
    req: Request<Body>,
    next: Next,
) -> Result<Response, AppError> {
    let user = req
        .extensions()
        .get::<AuthUser>()
        .ok_or_else(|| AppError::Unauthorized("missing auth context".to_string()))?;

    let allowed: Option<(String,)> = sqlx::query_as(
        "SELECT e.code
         FROM entitlements e
         JOIN user_entitlements ue ON ue.entitlement_id = e.id
         WHERE ue.user_id = ?
           AND e.code = ?
           AND (ue.expires_at IS NULL OR ue.expires_at > datetime('now'))",
    )
    .bind(&user.user_id)
    .bind(state.code)
    .fetch_optional(&state.app.db)
    .await?;

    if allowed.is_none() {
        return Err(AppError::Forbidden("entitlement required".to_string()));
    }

    Ok(next.run(req).await)
}
