# DietX 指标与埋点方案（初版）

**目标**
1. 定义产品成功指标与迭代依据。
2. 明确核心功能的关键埋点事件。
3. 支持快速验证差异化功能（计划与记录）。

**北极星指标**
1. 目标达成率（用户达到目标体重的比例）

**核心指标**
1. 7 日饮食记录率（至少 5/7 天有记录）
2. 计划执行度（实际摄入 vs 计划）
3. LLM 建议采纳率（建议 -> 用户执行）
4. 付费转化率（付费功能开放后）

**功能指标**
1. 模板使用率（计划模板被选择/保存的比例）
2. 计划版本留存（用户保留并切换版本的次数）
3. 拍照识别成功率（识别成功 / 上传）
4. 记录校正率（用户修改识别结果的比例）

**关键埋点事件**
1. `profile_completed`
2. `goal_created`
3. `plan_template_viewed`
4. `plan_template_selected`
5. `plan_version_saved`
6. `food_entry_added`
7. `food_photo_uploaded`
8. `food_photo_confirmed`
9. `llm_chat_started`
10. `llm_suggestion_applied`

**埋点字段（统一建议）**
1. `user_id`
2. `timestamp`
3. `feature`
4. `source`（入口来源）
5. `device`
6. `plan_version_id`（可选）
7. `template_id`（可选）

**迭代验证**
1. 模板使用率 < 20% -> 优化模板筛选与展示。
2. 拍照识别校正率 > 50% -> 优化识别与份量估算。
3. 计划执行度低 -> 强化 LLM 调整建议。
