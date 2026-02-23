use std::convert::Infallible;

use axum::{
    extract::State,
    response::sse::{Event, KeepAlive, Sse},
    Extension, Json,
};
use eventsource_stream::Eventsource;
use futures_util::{future::ready, StreamExt};
use serde::Serialize;
use tokio_stream::Stream;
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    errors::AppError,
    models::ChatRequest,
    state::AppState,
    time::now_rfc3339,
};

#[derive(Serialize)]
struct ChatMeta {
    session_id: String,
}

pub async fn chat_stream(
    State(state): State<AppState>,
    Extension(user): Extension<AuthUser>,
    Json(req): Json<ChatRequest>,
) -> Result<Sse<impl Stream<Item = Result<Event, Infallible>>>, AppError> {
    if req.message.trim().is_empty() {
        return Err(AppError::BadRequest("message is required".to_string()));
    }

    if let Some(user_id) = req.user_id.as_deref() {
        if user_id != user.user_id {
            return Err(AppError::Forbidden("user_id mismatch".to_string()));
        }
    }

    let session_id = match req.session_id {
        Some(id) => {
            let exists: Option<(i64,)> =
                sqlx::query_as("SELECT 1 FROM sessions WHERE id = ? AND user_id = ? AND deleted_at IS NULL")
                    .bind(&id)
                    .bind(&user.user_id)
                    .fetch_optional(&state.db)
                    .await?;
            if exists.is_none() {
                return Err(AppError::Forbidden("session not found".to_string()));
            }
            id
        }
        None => {
            let now = now_rfc3339();
            let id = Uuid::new_v4().to_string();
            sqlx::query(
                "INSERT INTO sessions (id, user_id, created_at, updated_at, deleted_at)
                 VALUES (?, ?, ?, ?, NULL)",
            )
            .bind(&id)
            .bind(&user.user_id)
            .bind(now.clone())
            .bind(now)
            .execute(&state.db)
            .await?;
            id
        }
    };

    let now = now_rfc3339();
    let user_message_id = Uuid::new_v4().to_string();
    sqlx::query(
        "INSERT INTO messages (id, session_id, role, content, created_at)
         VALUES (?, ?, ?, ?, ?)",
    )
    .bind(&user_message_id)
    .bind(&session_id)
    .bind("user")
    .bind(&req.message)
    .bind(now.clone())
    .execute(&state.db)
    .await?;

    sqlx::query("UPDATE sessions SET updated_at = ? WHERE id = ? AND user_id = ? AND deleted_at IS NULL")
        .bind(now)
        .bind(&session_id)
        .bind(&user.user_id)
        .execute(&state.db)
        .await?;

    if state.llm.base_url.is_empty() || state.llm.api_key.is_empty() {
        return Err(AppError::Config(
            "LLM_BASE_URL or LLM_API_KEY not configured".to_string(),
        ));
    }

    let payload = serde_json::json!({
        "model": state.llm.model,
        "stream": true,
        "messages": [
            { "role": "user", "content": req.message }
        ]
    });

    let response = reqwest::Client::new()
        .post(&state.llm.base_url)
        .bearer_auth(&state.llm.api_key)
        .json(&payload)
        .send()
        .await
        .map_err(|_| AppError::Config("LLM request failed".to_string()))?;

    if !response.status().is_success() {
        return Err(AppError::Config(format!(
            "LLM request failed: {}",
            response.status()
        )));
    }

    let meta_event = {
        let json = serde_json::to_string(&ChatMeta {
            session_id: session_id.clone(),
        })
        .unwrap_or_else(|_| "{\"session_id\":\"\"}".to_string());
        tokio_stream::once(Ok(Event::default().event("meta").data(json)))
    };

    let token_stream = response
        .bytes_stream()
        .eventsource()
        .take_while(|event| {
            let done = matches!(event, Ok(ev) if ev.data == "[DONE]");
            ready(!done)
        })
        .filter_map(|event| async {
            match event {
                Ok(ev) => {
                    let parsed: serde_json::Value = match serde_json::from_str(&ev.data) {
                        Ok(v) => v,
                        Err(err) => {
                            tracing::warn!(error = ?err, "llm chunk parse error");
                            return None;
                        }
                    };

                    let token = parsed
                        .pointer("/choices/0/delta/content")
                        .and_then(|v| v.as_str())
                        .or_else(|| parsed.pointer("/choices/0/text").and_then(|v| v.as_str()))
                        .unwrap_or("");

                    if token.is_empty() {
                        return None;
                    }

                    Some(Ok(Event::default().event("message").data(token)))
                }
                Err(err) => {
                    tracing::warn!(error = ?err, "llm stream error");
                    None
                }
            }
        });

    let stream = meta_event.chain(token_stream);

    Ok(Sse::new(stream).keep_alive(KeepAlive::default()))
}
