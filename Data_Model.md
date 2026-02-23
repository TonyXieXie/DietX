# DietX 数据模型与数据库设计（初版）

**目标**
1. 支持核心业务：目标与计划、饮食记录、LLM 会话。
2. 支持同步、权益与后续付费扩展。
3. 结构可扩展，尽量避免早期写死。

**核心表（服务端）**

1. `users`
- `id` (PK)
- `email` (unique)
- `created_at`

2. `user_profiles`
- `user_id` (PK/FK)
- `gender`
- `height_cm`
- `weight_kg`
- `age`
- `activity_level`
- `diet_style`
- `allergies` (json)
- `updated_at`

3. `goals`
- `id` (PK)
- `user_id` (FK)
- `target_weight_kg`
- `target_date`
- `daily_calories`
- `macro_target` (json)
- `status`
- `created_at`
- `updated_at`

4. `plan_versions`
- `id` (PK)
- `user_id` (FK)
- `goal_id` (FK)
- `title`
- `plan_payload` (json)
- `created_at`

5. `plan_templates`
- `id` (PK)
- `title`
- `tags` (json)
- `payload` (json)
- `created_at`
- `updated_at`

6. `food_entries`
- `id` (PK)
- `user_id` (FK)
- `name`
- `calories`
- `protein`
- `carbs`
- `fat`
- `eaten_at`
- `created_at`
- `updated_at`
- `deleted_at` (nullable)

7. `recipes`
- `id` (PK)
- `user_id` (FK)
- `title`
- `ingredients` (json)
- `nutrition` (json)
- `created_at`
- `updated_at`

8. `sessions`
- `id` (PK)
- `user_id` (FK)
- `title`
- `created_at`
- `updated_at`

9. `messages`
- `id` (PK)
- `session_id` (FK)
- `role`
- `content`
- `created_at`

10. `entitlements`
- `id` (PK)
- `code` (unique)
- `title`
- `description`

11. `user_entitlements`
- `user_id` (FK)
- `entitlement_id` (FK)
- `expires_at` (nullable)
- `created_at`

12. `sync_settings`
- `user_id` (FK)
- `domains` (json)
- `updated_at`

13. `sync_cursors`
- `user_id` (FK)
- `domain`
- `last_sync_at`

**同步域建议**
1. `food_entries`
2. `goals`
3. `plan_versions`
4. `sessions`（摘要）
5. `user_profiles`

**关键字段约定**
1. 同步字段：`updated_at` + 可选 `deleted_at`
2. 软删除统一使用 `deleted_at`
3. 时间统一使用 UTC ISO-8601

**索引建议**
1. `food_entries(user_id, eaten_at)`
2. `goals(user_id, updated_at)`
3. `plan_versions(user_id, created_at)`
4. `sessions(user_id, updated_at)`
5. `messages(session_id, created_at)`

**迁移策略**
1. MVP 使用 SQLite。
2. 表字段尽量与 Postgres 兼容（避免 SQLite 特有类型）。
3. 迁移到 Postgres 后再加分区或全文索引。
