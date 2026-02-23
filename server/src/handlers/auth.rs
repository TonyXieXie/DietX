use axum::{extract::State, Json};
use uuid::Uuid;

use crate::{
    auth::create_token,
    errors::AppError,
    models::{LoginRequest, LoginResponse, RegisterRequest},
    state::AppState,
    time::now_rfc3339,
};

pub async fn login(
    State(state): State<AppState>,
    Json(req): Json<LoginRequest>,
) -> Result<Json<LoginResponse>, AppError> {
    if req.email.trim().is_empty() || req.password.trim().is_empty() {
        return Err(AppError::BadRequest("email and password are required".to_string()));
    }

    let existing: Option<(String,)> = sqlx::query_as("SELECT id FROM users WHERE email = ?")
        .bind(&req.email)
        .fetch_optional(&state.db)
        .await?;

    let user_id = if let Some((id,)) = existing {
        id
    } else {
        let id = Uuid::new_v4().to_string();
        sqlx::query("INSERT INTO users (id, email, created_at) VALUES (?, ?, ?)")
            .bind(&id)
            .bind(&req.email)
            .bind(now_rfc3339())
            .execute(&state.db)
            .await?;
        id
    };

    sqlx::query(
        "INSERT OR IGNORE INTO user_entitlements (user_id, entitlement_id, created_at)
         SELECT ?, e.id, ? FROM entitlements e WHERE e.code = ?",
    )
    .bind(&user_id)
    .bind(now_rfc3339())
    .bind("llm_chat")
    .execute(&state.db)
    .await?;

    let token = create_token(&user_id, &state.jwt_secret, 3600)?;
    Ok(Json(LoginResponse {
        user_id,
        access_token: token,
        expires_in: 3600,
    }))
}

/// Phone-only registration (currently acts like "register or login").
///
/// Security note: this is intentionally minimal for MVP and does not verify phone ownership.
pub async fn register(
    State(state): State<AppState>,
    Json(req): Json<RegisterRequest>,
) -> Result<Json<LoginResponse>, AppError> {
    let phone = req.phone.trim();
    if phone.is_empty() {
        return Err(AppError::BadRequest("phone is required".to_string()));
    }

    let existing: Option<(String,)> = sqlx::query_as("SELECT id FROM users WHERE phone = ?")
        .bind(phone)
        .fetch_optional(&state.db)
        .await?;

    let user_id = if let Some((id,)) = existing {
        id
    } else {
        let id = Uuid::new_v4().to_string();
        let email_placeholder = format!("phone:{phone}");

        // `users.email` is NOT NULL (legacy from early schema), so we store a placeholder for now.
        sqlx::query("INSERT INTO users (id, email, phone, created_at) VALUES (?, ?, ?, ?)")
            .bind(&id)
            .bind(&email_placeholder)
            .bind(phone)
            .bind(now_rfc3339())
            .execute(&state.db)
            .await?;

        id
    };

    sqlx::query(
        "INSERT OR IGNORE INTO user_entitlements (user_id, entitlement_id, created_at)
         SELECT ?, e.id, ? FROM entitlements e WHERE e.code = ?",
    )
    .bind(&user_id)
    .bind(now_rfc3339())
    .bind("llm_chat")
    .execute(&state.db)
    .await?;

    let token = create_token(&user_id, &state.jwt_secret, 3600)?;
    Ok(Json(LoginResponse {
        user_id,
        access_token: token,
        expires_in: 3600,
    }))
}
