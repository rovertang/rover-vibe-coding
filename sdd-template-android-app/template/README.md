# <项目名> — Android APP

> 本项目采用 **SDD（规格驱动开发）**，流程骨架来自「Android APP 通用 SDD 模板」。
> 控制器：OpenSpec 1.15.0 变更目录模型（薄用，不安装 CLI）。
> 与官方的结构对照与升级方式见 [`openspec/UPSTREAM.md`](openspec/UPSTREAM.md)。

## 这是什么

- 一套流程骨架，让人和 AI 在同一个事实源上协作：规格 → 计划 → 实现 → 验证 → 归档。
- 不是文档运动：一个变更 3–6 份文件，小改动 3 份即可。
- 硬约束不靠自觉：`scripts/check.ps1` + 本地 CI + 人工门禁。

## 快速开始

Windows 和 Linux 均使用 PowerShell 7（`pwsh`）。可选的结构检查 Hook 需要 Git 2.35 或更新版。`ci.ps1` 根据平台选择 `gradlew.bat` 或 `gradlew`。手动执行 Gradle 示例时，Windows PowerShell 使用 `.\gradlew.bat`，Linux 使用 `./gradlew`。

```powershell
# 1. 校验骨架是否完整
pwsh scripts/check.ps1

# 2. 可选：安装结构检查 Hook
pwsh scripts/install-hooks.ps1

# 3. 本地 CI（结构 + lint + 单测；工程未就绪时自动跳过 Gradle）
pwsh scripts/ci.ps1

# 4. 开始一个变更
Copy-Item -Recurse openspec/changes/_template openspec/changes/2026-01-01-my-change
```

然后按顺序填：`proposal.md`（+ `specs/<capability>/spec.md`）→（`experience.md` / `design.md`，按规模）→ `tasks.md` → 实现 → `verify.md` → 归档。

## 结构检查与项目已有 Hook

自动检查需要 PowerShell 7（`pwsh`）。安装脚本会保留已有的 `pre-commit` 和 `core.hooksPath`。如果已有 Hook，在 Git 实际使用的 `pre-commit` 中调用 `pwsh -NoProfile -File scripts/check.ps1 -Quick`，保留原有检查，并让任一检查失败时退出非零。

## 目录

| 路径 | 作用 |
|---|---|
| `AGENTS.md` | AI 入口：必读、硬规则速查、禁止项、生成规则、汇报格式 |
| `openspec/project.md` | 宪法：R1–R13 条款与强制手段、门禁、生成规则 |
| `openspec/UPSTREAM.md` | 与 OpenSpec 官方的对齐记录、差异、升级流程 |
| `openspec/specs/` | 已固化能力规格（归档时合并，不预置清单） |
| `openspec/changes/` | 变更：模板、活跃变更、归档 |
| `scripts/check.ps1` | 结构校验（L1 层硬约束） |
| `scripts/ci.ps1` | 本地 CI：结构 + lint + 单测 |
| `configs/` | Android Lint / detekt / ktlint 通用配置与接法 |
| `docs/adr/` | 架构与流程决策记录 |

## 三层约束

| 层 | 内容 | 谁能拦住 |
|---|---|---|
| L0 说明 | `AGENTS.md` / `project.md` | 没人，靠自觉 |
| L1 结构 | 变更齐套、条款引用、证据、DRAFT | `check.ps1` + pre-commit |
| L2/L3 结果 | 静态检查、单测、构建、走查 | Gradle + `ci.ps1` + 人 |
| L4 制度 | 门禁签字、发版评审 | 人 |

**只写文档不接 L1–L4 就是空转。**

## 接入后先做三件事

1. 改 `openspec/project.md` §1（项目定位）与 §7（TBD）。
2. 改 `AGENTS.md` 第 6 节（TBD）。
3. 跑一次 `pwsh scripts/check.ps1`，确认全绿。

## 从零开始时先读这个

新项目、或只有需求没有产品/设计文档时，按 [`docs/项目启动指南.md`](docs/项目启动指南.md) 走：
**边界 → 骨架 → 第一条主链路 → 能力铺开 → 细节批处理**，五个阶段各有产物与验收标准。
