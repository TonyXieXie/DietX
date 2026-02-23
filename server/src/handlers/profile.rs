use axum::{extract::State, Extension, Json};

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::{GetProfileResponse, UpsertProfileRequest, UserProfile},
    state::AppState,
    time::now_rfc3339,
};

pub async fn get_profile(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
) -> Result<Json<GetProfileResponse>, AppError> {
    let profile = sqlx::query_as::<_, UserProfile>(
        "SELECT user_id, gender, height_cm, weight_kg, updated_at
         FROM user_profiles
         WHERE user_id = ?
           AND deleted_at IS NULL",
    )
    .bind(&user.user_id)
    .fetch_optional(&state.db)
    .await?;

    Ok(Json(GetProfileResponse {
        is_complete: profile.is_some(),
        profile,
    }))
}

pub async fn upsert_profile(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Json(input): Json<UpsertProfileRequest>,
) -> Result<Json<GetProfileResponse>, AppError> {
    let gender = input.gender.trim();
    if gender.is_empty() {
        return Err(AppError::BadRequest("gender is required".to_string()));
    }
    if !(gender == "male" || gender == "female" || gender == "other" || gender == "unknown") {
        return Err(AppError::BadRequest("invalid gender".to_string()));
    }
    if !(80..=260).contains(&input.height_cm) {
        return Err(AppError::BadRequest("height_cm out of range".to_string()));
    }
    if !(20.0..=500.0).contains(&input.weight_kg) {
        return Err(AppError::BadRequest("weight_kg out of range".to_string()));
    }

    let now = now_rfc3339();

    sqlx::query(
        "INSERT INTO user_profiles (user_id, gender, height_cm, weight_kg, created_at, updated_at, deleted_at)
         VALUES (?, ?, ?, ?, ?, ?, NULL)
         ON CONFLICT(user_id) DO UPDATE SET
           gender = excluded.gender,
           height_cm = excluded.height_cm,
           weight_kg = excluded.weight_kg,
           updated_at = excluded.updated_at,
           deleted_at = NULL",
    )
    .bind(&user.user_id)
    .bind(gender)
    .bind(input.height_cm)
    .bind(input.weight_kg)
    .bind(now.clone())
    .bind(now)
    .execute(&state.db)
    .await?;

    let profile = sqlx::query_as::<_, UserProfile>(
        "SELECT user_id, gender, height_cm, weight_kg, updated_at
         FROM user_profiles
         WHERE user_id = ?
           AND deleted_at IS NULL",
    )
    .bind(&user.user_id)
    .fetch_one(&state.db)
    .await?;

    Ok(Json(GetProfileResponse {
        is_complete: true,
        profile: Some(profile),
    }))
}

