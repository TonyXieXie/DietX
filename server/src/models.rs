use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use sqlx::FromRow;

#[derive(Deserialize)]
pub struct LoginRequest {
    pub email: String,
    pub password: String,
}

#[derive(Deserialize)]
pub struct RegisterRequest {
    pub phone: String,
}

#[derive(Serialize)]
pub struct LoginResponse {
    pub user_id: String,
    pub access_token: String,
    pub expires_in: i64,
}

#[derive(Serialize, Deserialize, FromRow)]
pub struct UserProfile {
    pub user_id: String,
    pub gender: String,
    pub height_cm: i64,
    pub weight_kg: f64,
    pub updated_at: String,
}

#[derive(Deserialize)]
pub struct UpsertProfileRequest {
    pub gender: String,
    pub height_cm: i64,
    pub weight_kg: f64,
}

#[derive(Serialize)]
pub struct GetProfileResponse {
    pub profile: Option<UserProfile>,
    pub is_complete: bool,
}

#[derive(Deserialize)]
pub struct ChatRequest {
    pub user_id: Option<String>,
    pub session_id: Option<String>,
    pub message: String,
}

#[derive(Deserialize)]
pub struct FoodEntryInput {
    pub user_id: Option<String>,
    pub name: String,
    pub calories: i64,
    pub protein: Option<i64>,
    pub carbs: Option<i64>,
    pub fat: Option<i64>,
    pub eaten_at: Option<String>,
}

#[derive(Serialize, FromRow)]
pub struct FoodEntry {
    pub id: String,
    pub user_id: String,
    pub name: String,
    pub calories: i64,
    pub protein: Option<i64>,
    pub carbs: Option<i64>,
    pub fat: Option<i64>,
    pub eaten_at: String,
}

#[derive(Serialize, FromRow)]
pub struct Session {
    pub id: String,
    pub user_id: String,
    pub title: Option<String>,
    pub created_at: String,
}

#[derive(Serialize, FromRow)]
pub struct Message {
    pub id: String,
    pub session_id: String,
    pub role: String,
    pub content: String,
    pub created_at: String,
}

#[derive(Serialize)]
pub struct SessionDetail {
    pub session: Session,
    pub messages: Vec<Message>,
}

#[derive(Deserialize)]
pub struct UserQuery {
    pub user_id: String,
}

#[derive(Deserialize)]
pub struct SyncPullRequest {
    pub since: Option<String>,
    pub domains: Vec<String>,
}

#[derive(Serialize)]
pub struct SyncPullResponse {
    pub domains: HashMap<String, SyncDomainPayload>,
    pub next_since: String,
}

#[derive(Serialize, Deserialize)]
pub struct SyncDomainPayload {
    pub items: Vec<serde_json::Value>,
    pub deleted: Vec<String>,
}

#[derive(Deserialize)]
pub struct SyncPushRequest {
    pub domains: HashMap<String, SyncDomainPush>,
}

#[derive(Serialize, Deserialize)]
pub struct SyncDomainPush {
    pub upserts: Vec<serde_json::Value>,
    pub deletes: Vec<String>,
}

#[derive(Serialize)]
pub struct EntitlementsResponse {
    pub entitlements: Vec<String>,
}

#[derive(Deserialize)]
pub struct FoodVisionRequest {
    pub image_base64: Option<String>,
    pub image_url: Option<String>,
}

#[derive(Serialize)]
pub struct FoodVisionItem {
    pub name: String,
    pub calories: i64,
    pub confidence: f32,
}

#[derive(Serialize)]
pub struct FoodVisionResponse {
    pub items: Vec<FoodVisionItem>,
}
