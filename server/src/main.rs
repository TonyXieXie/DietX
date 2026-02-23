mod auth;
mod errors;
mod entitlements;
mod handlers;
mod models;
mod state;
mod time;

use std::env;
use std::path::Path;
use std::str::FromStr;

use axum::{middleware, routing::get, routing::post, Router};
use sqlx::sqlite::{SqliteConnectOptions, SqlitePoolOptions};
use tokio::net::TcpListener;
use tower_http::{cors::CorsLayer, trace::TraceLayer};
use tracing_subscriber::EnvFilter;

use crate::{
    auth::auth_middleware,
    entitlements::{entitlement_middleware, EntitlementState},
    state::AppState,
    state::LlmConfig,
};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    dotenvy::dotenv().ok();
    tracing_subscriber::fmt()
        .with_env_filter(EnvFilter::from_default_env().add_directive("info".parse()?))
        .init();

    let db_url = env::var("DATABASE_URL").unwrap_or_else(|_| "sqlite:data/dietx.db".to_string());

    // SQLx defaults to NOT creating a missing SQLite file, so opt in explicitly.
    let sqlite_opts = SqliteConnectOptions::from_str(&db_url)?.create_if_missing(true);
    let db_filename = sqlite_opts.clone().get_filename().into_owned();
    if db_filename.as_path() != Path::new(":memory:") {
        if let Some(parent) = db_filename.parent() {
            if !parent.as_os_str().is_empty() {
                std::fs::create_dir_all(parent)?;
            }
        }
    }

    let db = SqlitePoolOptions::new()
        .max_connections(5)
        .connect_with(sqlite_opts)
        .await?;
    sqlx::migrate!("./migrations").run(&db).await?;

    let jwt_secret = env::var("JWT_SECRET").unwrap_or_else(|_| "dev-secret".to_string());
    let llm = LlmConfig {
        base_url: env::var("LLM_BASE_URL").unwrap_or_default(),
        api_key: env::var("LLM_API_KEY").unwrap_or_default(),
        model: env::var("LLM_MODEL").unwrap_or_else(|_| "default".to_string()),
    };

    let state = AppState { db, jwt_secret, llm };

    let llm_entitlement = EntitlementState {
        app: state.clone(),
        code: "llm_chat",
    };

    let protected = Router::new()
        .route(
            "/chat/stream",
            post(handlers::chat_stream).layer(middleware::from_fn_with_state(
                llm_entitlement,
                entitlement_middleware,
            )),
        )
        .route(
            "/food/entries",
            post(handlers::create_food_entry).get(handlers::list_food_entries),
        )
        .route("/profile", get(handlers::get_profile).put(handlers::upsert_profile))
        .route("/sessions", get(handlers::list_sessions))
        .route("/sessions/{id}", get(handlers::get_session))
        .route("/sync/pull", post(handlers::sync_pull))
        .route("/sync/push", post(handlers::sync_push))
        .route("/entitlements", get(handlers::entitlements))
        .route("/food/vision", post(handlers::food_vision))
        .layer(middleware::from_fn_with_state(
            state.clone(),
            auth_middleware,
        ));

    let api = Router::new()
        .route("/auth/login", post(handlers::login))
        .route("/auth/register", post(handlers::register))
        .merge(protected)
        .with_state(state);

    let app = Router::new()
        .route("/health", get(handlers::health))
        .nest("/api", api)
        .layer(CorsLayer::permissive())
        .layer(TraceLayer::new_for_http());

    let bind_addr = env::var("BIND_ADDR").unwrap_or_else(|_| "0.0.0.0:3000".to_string());
    let listener = TcpListener::bind(&bind_addr).await?;
    tracing::info!("listening on {}", bind_addr);
    axum::serve(listener, app).await?;

    Ok(())
}
