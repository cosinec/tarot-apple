# 星璃塔罗 · Aether Tarot (`tarot-apple`)

Native Apple clients (**iOS 26 / iPadOS / macOS**) built with **Swift 6**, **SwiftUI Liquid Glass**, **4-layer modular SwiftPM**, and **XcodeGen**.

## Core Highlights

- **完整 78 张韦特塔罗体系（78-Card RWS System）**：22 张大阿卡纳 + 四元素 56 张小阿卡纳（权杖 / 圣杯 / 宝剑 / 星币），支持正位/逆位开关、爱情/事业/财运/综合建议四维解读与肯定语。
- **7 大主流高可玩性牌阵**：每日星谕（连签打卡）、是与否灵摆速断、圣三角（时间之流）、圣三角（身心灵）、二选一抉择牌阵（5 张）、维纳斯恋人金字塔（5 张）、凯尔特十字秘阵（10 张）。
- **四段式沉浸仪式交互**：静心定念与灵感提问 → 长按星轨洗牌与切牌 → 78 张扇形滑选（含直觉快抽）→ 3D 视差翻牌与**元素生克综合解读引擎（Elemental Dignity Synthesis）**。
- **高复玩秘境工坊与图鉴收集**：78 牌点亮收集图鉴、实时天文月相能量仪、**灵魂牌/人格牌/流年牌诞生测算**、**塔罗直觉研习问答挑战（连击与段位成长）**、命运手札回顾。
- **三语实时无缝切换**：内置 `简体中文`、`繁體中文`、`English` 全量牌义、牌阵与界面本地化。
- **Liquid Glass 液态玻璃设计系统**：原生 iOS 26 `.glassEffect` + 琉璃星穹深色高对比卡片表面 + 纯矢量神圣几何塔罗牌面绘制（零外部坏链图片依赖）。
- **无感预留 AI 对话与会员定制扩展层**：`TarotAIConsultationService` 与 `DefaultEntitlementService` 已完成领域建模、Prompt 构建与状态接入；默认通过 `TarotFeatureFlags` 静默关闭，当前用户界面完全无感知，未来可一键开启。

## Quick Start

```bash
# Run engineering guards, CI self-tests, and all 4 SwiftPM test suites
bash ci/run_all_tests.sh

# Generate TarotApple.xcodeproj via XcodeGen
ruby ci/generate_project.rb
```
