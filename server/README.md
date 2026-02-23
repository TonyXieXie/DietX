# DietX Rust Backend (Axum + SSE + SQLite)

This backend provides:
- JWT auth
- LLM streaming via SSE (OpenAI-compatible)
- Food entries
- Session history
- Sync + entitlements + food vision (basic)

## Run
```bash
cargo run
```

## Base URL
- Health: `GET /health`
- API: `http://localhost:3000/api`

## Endpoints
- `POST /api/auth/login`
- `POST /api/auth/register` (phone-only, currently "register or login")
- `GET /api/entitlements`
- `POST /api/chat/stream` (SSE)
- `POST /api/food/entries`
- `GET /api/food/entries?user_id=...`
- `GET /api/profile`
- `PUT /api/profile`
- `GET /api/sessions?user_id=...`
- `GET /api/sessions/{id}`
- `POST /api/sync/pull`
- `POST /api/sync/push`
- `POST /api/food/vision`

## Notes
- `Authorization: Bearer <token>` required for all `/api/*` except login.
- `llm_chat` entitlement required for `/api/chat/stream` (auto-granted on login).
- Configure `LLM_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL` for LLM streaming.
- SQLite file DB default is `DATABASE_URL=sqlite:data/dietx.db` (created if missing).
