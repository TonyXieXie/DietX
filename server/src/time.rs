use chrono::{DateTime, SecondsFormat, Utc};

use crate::errors::AppError;

pub fn now_rfc3339() -> String {
    Utc::now().to_rfc3339_opts(SecondsFormat::Millis, true)
}

pub fn normalize_rfc3339(input: &str) -> Result<String, AppError> {
    let dt = DateTime::parse_from_rfc3339(input)
        .map_err(|_| AppError::BadRequest("invalid rfc3339 timestamp".to_string()))?;
    Ok(dt.with_timezone(&Utc)
        .to_rfc3339_opts(SecondsFormat::Millis, true))
}

