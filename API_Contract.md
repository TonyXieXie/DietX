# DietX API 合约文档（初版）

**目标**
1. 统一 Flutter 与 Rust 服务端的接口约定。
2. 支持鉴权、同步、LLM 转发与核心业务功能。
3. 可扩展、可版本化、可审计。

**通用约定**
1. Base URL: `/api`
2. 认证：`Authorization: Bearer <token>`
3. 时间格式：ISO-8601（UTC）
4. 错误返回：
```json
{ "error": "message", "code": "ERROR_CODE", "request_id": "..." }
```
5. 分页：
```json
{ "items": [], "next_cursor": "..." }
```

**Auth**
1. `POST /api/auth/login`
```json
{ "email": "user@example.com", "password": "xxx" }
```
```json
{ "user_id": "u_123", "access_token": "t_123", "expires_in": 3600 }
```

2. `POST /api/auth/register`（手机号注册；当前不做短信验证，等同“注册或登录”）
```json
{ "phone": "13800000000" }
```
```json
{ "user_id": "u_123", "access_token": "t_123", "expires_in": 3600 }
```

3. `POST /api/auth/refresh`
```json
{ "refresh_token": "rt_123" }
```
```json
{ "access_token": "t_456", "expires_in": 3600 }
```

**Entitlements**
1. `GET /api/entitlements`
```json
{ "entitlements": ["llm_chat", "advanced_analytics"] }
```

**Profile（基础信息）**
1. `GET /api/profile`
```json
{ "profile": { "gender": "male", "height_cm": 175, "weight_kg": 72.5 }, "is_complete": true }
```
未填写时：
```json
{ "profile": null, "is_complete": false }
```

2. `PUT /api/profile`
```json
{ "gender": "male", "height_cm": 175, "weight_kg": 72.5 }
```
```json
{ "profile": { "gender": "male", "height_cm": 175, "weight_kg": 72.5 }, "is_complete": true }
```

**Sync**
1. `POST /api/sync/pull`
```json
{
  "since": "2026-02-22T00:00:00Z",
  "domains": ["food_entries", "sessions", "goals"]
}
```
```json
{
  "domains": {
    "food_entries": { "items": [], "deleted": [] },
    "sessions": { "items": [], "deleted": [] }
  },
  "next_since": "2026-02-22T12:00:00Z"
}
```

2. `POST /api/sync/push`
```json
{
  "domains": {
    "food_entries": { "upserts": [], "deletes": [] },
    "goals": { "upserts": [], "deletes": [] }
  }
}
```
```json
{ "status": "ok" }
```

**Food**
1. `POST /api/food/entries`
```json
{
  "user_id": "u_123",
  "name": "鸡胸肉",
  "calories": 220,
  "protein": 40,
  "carbs": 0,
  "fat": 4,
  "eaten_at": "2026-02-22T12:00:00Z"
}
```
```json
{ "id": "fe_123", "name": "鸡胸肉", "calories": 220 }
```

2. `GET /api/food/entries?user_id=...&cursor=...`
```json
{ "items": [], "next_cursor": "..." }
```

**Goal & Plan**
1. `GET /api/plan/templates`
```json
{ "items": [ { "id": "pt_1", "title": "高蛋白减脂" } ] }
```

2. `POST /api/plan/generate`
```json
{ "user_id": "u_123", "constraints": { "style": "high_protein" } }
```
```json
{ "plan_id": "p_123", "templates": [] }
```

**Chat**
1. `POST /api/chat/stream` (SSE)
- Event `meta`:
```json
{ "session_id": "s_123" }
```
- Event `message`: token/segment

**Vision**
1. `POST /api/food/vision`
```json
{ "image_base64": "...", "user_id": "u_123" }
```
```json
{ "items": [{ "name": "米饭", "calories": 200, "confidence": 0.78 }] }
```

**错误码（初版）**
1. `UNAUTHORIZED`
2. `FORBIDDEN`
3. `INVALID_REQUEST`
4. `NOT_FOUND`
5. `RATE_LIMITED`
