use axum::Json;

use crate::{
    errors::AppError,
    models::{FoodVisionItem, FoodVisionRequest, FoodVisionResponse},
};

pub async fn food_vision(
    Json(req): Json<FoodVisionRequest>,
) -> Result<Json<FoodVisionResponse>, AppError> {
    if req.image_base64.as_deref().unwrap_or("").is_empty()
        && req.image_url.as_deref().unwrap_or("").is_empty()
    {
        return Err(AppError::BadRequest(
            "image_base64 or image_url is required".to_string(),
        ));
    }

    Ok(Json(FoodVisionResponse {
        items: vec![FoodVisionItem {
            name: "示例食物".to_string(),
            calories: 200,
            confidence: 0.5,
        }],
    }))
}
