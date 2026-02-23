# DietX 代码框架设计（Flutter + Rust）

**目标**
1. 前端承载大部分业务逻辑，后端负责鉴权、同步、权益与 LLM 转发。
2. 目标与计划、饮食记录是差异化核心，结构上便于快速迭代。
3. 可配置同步域与可扩展付费权益，避免早期写死。

**代码仓库结构（建议）**
1. `app/` Flutter 客户端
2. `server/` Rust 服务端
3. `docs/` 设计文档与规范

**Flutter 客户端结构**
1. `app/lib/main.dart` 启动入口
2. `app/lib/app.dart` 路由与应用壳
3. `app/lib/core/` 通用基础能力
4. `app/lib/features/` 业务模块
5. `app/lib/shared/` 可复用组件与工具

**core 目录建议**
1. `core/network/` API 客户端、鉴权拦截、错误处理
2. `core/storage/` 本地数据库、缓存、加密存储
3. `core/sync/` 同步队列、冲突处理、同步域配置
4. `core/entitlements/` 权益状态缓存与判定
5. `core/llm/` 对话流式处理、SSE 解码
6. `core/telemetry/` 日志与事件埋点

**features 目录建议**
1. `features/profile/` 建档与偏好
2. `features/goal_plan/` 目标与计划（差异化）
3. `features/food_log/` 饮食记录（差异化）
4. `features/analytics/` 统计分析
5. `features/chat/` LLM 对话
6. `features/subscription/` 订阅与权益提示

**目标与计划（Flutter 模块细化）**
1. `goal_plan/domain/` 目标、计划、版本、约束、模板模型
2. `goal_plan/data/` 模板拉取、本地缓存、计划版本存储
3. `goal_plan/ui/` 目标设定、模板选择、计划编辑、版本对比

**饮食记录（Flutter 模块细化）**
1. `food_log/domain/` 食物、餐次、菜谱、识别结果模型
2. `food_log/data/` 食物库、本地记录、照片识别上传
3. `food_log/ui/` 快速记录、拍照识别确认、模板复用

**状态管理**
1. 每个 feature 持有独立状态与事件处理。
2. 业务逻辑集中在 domain 层，UI 只负责展示与交互。

**Rust 服务端结构（当前基础上扩展）**
1. `server/src/main.rs` 入口与路由
2. `server/src/state.rs` 应用状态
3. `server/src/handlers/` 路由处理
4. `server/src/models.rs` API 与数据库模型
5. `server/src/services/` 业务服务层
6. `server/src/infra/` 数据库与外部依赖

**服务端模块建议**
1. `handlers/auth.rs` 登录、Token 刷新
2. `handlers/chat.rs` LLM SSE 流式转发
3. `handlers/sync.rs` 同步拉取与上传
4. `handlers/entitlements.rs` 权益校验与查询
5. `handlers/food.rs` 食物记录基础 API
6. `handlers/plan.rs` 计划模板与版本 API

**服务端 services 层建议**
1. `services/llm_proxy.rs` 模型请求、系统提示词与上下文裁剪
2. `services/sync.rs` 同步域配置、增量策略、冲突处理
3. `services/entitlements.rs` 权益校验与策略
4. `services/plan_templates.rs` 模板生成与过滤
5. `services/food_vision.rs` 图片识别与热量估算

**同步机制（代码框架）**
1. `core/sync/SyncManager` 负责队列与状态
2. 同步 API 统一入口 `POST /sync/pull` 与 `POST /sync/push`
3. 每个同步域独立处理，数据模型包含 `updated_at` 与 `deleted_at`
4. 冲突策略默认 Last-Write-Wins，可在服务端替换

**权益机制（代码框架）**
1. `Entitlements` 本地缓存 + 服务端权威
2. 服务端中间件 `require_entitlement("xxx")`
3. 客户端根据权益动态显示或隐藏功能

**LLM 流式对话（代码框架）**
1. 客户端用 SSE 解码 token 流
2. 服务端 `LLMProxy` 统一调用与计费
3. 支持中断与重试

**饮食模板生成（代码框架）**
1. `PlanTemplateService` 读取基础数据与规则
2. 调用 LLM 生成模板草案
3. `TemplateValidator` 做安全阈值与禁忌校验
4. 返回多版本模板，客户端可保存与编辑

**拍照识别（代码框架）**
1. 客户端拍照上传 -> `POST /food/vision`
2. 服务端调用图像识别 + LLM 结构化输出
3. 返回候选食物与置信度，客户端确认后入库

**关键数据模型（建议）**
1. `UserProfile` 基础信息与偏好
2. `GoalPlan` 目标、热量、周期、版本
3. `PlanTemplate` 模板、标签、约束
4. `FoodEntry` 食物记录
5. `Recipe` 菜谱与组合
6. `Session` 对话会话
7. `Message` 对话消息

**接口规划（示例）**
1. `POST /auth/login`
2. `POST /chat/stream`
3. `POST /sync/pull`
4. `POST /sync/push`
5. `GET /entitlements`
6. `GET /plan/templates`
7. `POST /plan/generate`
8. `POST /food/vision`
9. `POST /food/entries`
10. `GET /food/entries`

**扩展路线**
1. LLM 与图像识别供应商可替换
2. SQLite 可迁移至 Postgres
3. 同步域与权限可配置
