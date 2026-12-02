# agent-pm

`agent-pm` 是一个面向 Claude Code / Codex skill、`CLAUDE.md` 指令文件和 MCP Server 项目的产品经理型审查 skill。它不做通用 code review，而是从产品、指令、工作流和收敛性角度识别 agent 项目中的高价值问题，并支持在同一闭环内完成修复与验证。

当前版本：`3.0.14`

## 核心能力

- 审查 skill、`CLAUDE.md`、MCP Server 项目的指令清晰度、逻辑完整性和设计质量
- 基于 `issue_id`、状态和验收条件管理问题生命周期
- 在修复阶段执行验证模式，避免重新开放式审查
- 按问题选择改进方式，并通过适当的案例和证据验证效果
- 按用户请求提供产品评审、多维度评分和发展方向建议
- 记录候选规则和候选修复模板，支持跨项目进化

## 使用方式

触发方式：

```text
/agent-pm [path] [--score]
```

- 不带路径时，先询问用户要审查哪个项目
- 审查模式优先进入模式 A
- 已确认问题的修复进入模式 B
- 新 skill 创建构思先进入模式 C 做澄清
- 产品评分/评审进入模式 D
- `--score` 或直接说"产品评分"可直接进入评分模式

## 工作流概览

1. 模式 A：技术审查，固定 `ReviewSpec`，围绕真实任务追踪关键路径、验证证据并以清单补漏
2. 交互确认：将问题标记为 `accepted`、`rejected` 或 `deferred`
3. 模式 B：仅修复 `accepted` 的 P0/P1，并在验证模式中检查验收条件和直接回归
4. 模式 D：产品评审/评分，独立进入，执行三方评估、维度评分、发展方向和用户接受策略
5. 台账更新：同步 issue 状态、产品评审状态、候选规则与候选修复模板

## 目录结构

```text
agent-pm/
├── SKILL.md
├── README.md
├── CHANGELOG.md
└── references/
    ├── anti-patterns.md
    ├── best-practices.md
    ├── checklist.md
    ├── faq.md
    ├── issue-ledger.md
    ├── mode-a.md
    ├── mode-b.md
    ├── mode-c.md
    ├── mode-d.md
    ├── quick-start.md
    ├── report-templates.md
    ├── skill-brief-questions.md
    ├── examples/
    │   ├── example-fix-flow.md
    │   ├── example-product-review.md
    │   └── example-review-output.md
    └── extended/ (按需加载)
        ├── best-practices-extended.md
        ├── checklist-fix-methods.md
        ├── mode-a-details.md
        └── rubric-scoring.md
```

## 关键文件

- `SKILL.md`：主入口、模式选择、核心原则和总体约束
- `references/anti-patterns.md`：反模式与歧义消解手册（聚合所有流程中的反例和常见误区）
- `references/mode-a.md`：审查阶段流程
- `references/mode-b.md`：修复与验证阶段流程
- `references/mode-c.md`：新 skill 创建前澄清流程
- `references/mode-d.md`：产品评审/评分独立流程
- `references/report-templates.md`：审查、修复验证、产品评审和保存报告模板
- `references/issue-ledger.md`：issue 生命周期、ReviewSpec 和产品评审状态记录
- `references/checklist.md`：逐维度审查清单
- `references/best-practices.md`：核心最佳实践模式
- `references/quick-start.md`：快速开始指南
- `references/faq.md`：常见问题解答
- `references/examples/`：完整示例（审查报告、修复流程、产品评审）
- `references/extended/`：按需加载的扩展内容（修复方法、详细流程、评分标准等）

## WorkBuddy 适配

格式、分支、目录和打包步骤见 [WorkBuddy 适配规则](WORKBUDDY.md)。

## 版本说明

详见 [CHANGELOG.md](CHANGELOG.md)。
