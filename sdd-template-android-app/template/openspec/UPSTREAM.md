# UPSTREAM — 与 OpenSpec 官方的对齐记录

> 目的：说清"哪些是官方结构、哪些是本模板自己加的"，以及**官方升级时怎么跟**。
> 复制到新项目后，这一页不需要改；升级时只改版本号和差异表。

---

## 1. 对齐锚点

| 项 | 值 |
|---|---|
| 上游项目 | [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec)（MIT） |
| 对齐版本 | **1.15.0**（npm `@fission-ai/openspec`） |
| 对齐日期 | 2026-10-28 |
| 事实来源 | ① 官方 README（`raw.githubusercontent.com` 拉取）② npm registry 版本元数据 |
| 是否安装 CLI | **不安装**。本模板只使用其目录约定，不依赖命令行 |
| 遥测 | 不安装 CLI 即无遥测；若将来安装，必须 `openspec config set telemetry.enabled false`（或 `OPENSPEC_TELEMETRY=0`），见 R12 |

## 2. 官方结构快照（1.15.0）

| 项 | 官方形态 |
|---|---|
| 变更目录 | `openspec/changes/<change-name>/` |
| 变更文件 | `proposal.md`、`specs/`（需求与场景）、`design.md`、`tasks.md` |
| 归档路径 | `openspec/changes/archive/YYYY-MM-DD-<change-name>/` |
| 能力规格 | `openspec/specs/<capability>/spec.md`，`## ADDED Requirements` / `### Requirement:` / `#### Scenario:` |
| 命令（默认 profile） | `/opsx:explore`、`/opsx:propose <name>`、`/opsx:apply`、`/opsx:archive` |
| 命令（扩展 profile） | `/opsx:new`、`/opsx:continue`、`/opsx:ff`、`/opsx:verify`、`/opsx:bulk-archive`、`/opsx:onboard` |
| 命令在各工具的拼写 | Codex `$openspec-propose`；Cursor/Copilot `/opsx-propose`；Amazon Q `@opsx-propose` |
| CLI | 单文件二进制（无需 Node）；也可 npm（Node ≥ 20.19）、brew、nix |
| 生命周期 | `openspec init` 初始化；`openspec update` 重新生成 AI 指令；`openspec config` 管理配置 |
| 官方立场 | "fluid not rigid / no rigid phase gates"——不内置强制阶段门禁 |

## 3. 本模板的扩展（官方没有的部分）

| 扩展 | 位置 | 为什么加 |
|---|---|---|
| 宪法层 | `openspec/project.md` | 官方无"项目级不可协商条款"的概念；我们需要 R1–R13 供人机共同引用 |
| 交互规格 | `changes/<id>/experience.md` | 官方 `specs/` 偏行为断言，承载不了状态矩阵 / 交互状态机 / 页面约束 |
| 验证证据 | `changes/<id>/verify.md` | 官方 `tasks.md` 只有勾选；我们需要命令 + 输出 + 签字（R5/R6） |
| 门禁 G0–G5 | `project.md` §4 | 官方"无 rigid gates"是产品选择；团队治理仍需要确认点（R12） |
| 结构校验 | `scripts/check.ps1` | 把"写了没有、引没引用条款、有没有证据"变成可判定 |
| 本地 CI | `scripts/ci.ps1` | 一条命令跑完所有检查，无需远端流水线 |
| 中文正文 | 全部文档 | 团队语言 |

**边界原则：扩展只能"加文件、加检查"，不能改官方目录名与文件语义。**
否则将来引入官方 CLI 时，`openspec validate` / `openspec update` 会与我们的结构冲突。

## 4. 我们实际依赖官方的什么（耦合面）

只有三样，越小越好：

1. `openspec/` 目录名；
2. `changes/<id>/` 下 `proposal.md` / `tasks.md` / `design.md` / `specs/` 的**文件名**；
3. `archive/YYYY-MM-DD-<id>/` 的归档路径形状。

**不依赖**：命令语义、CLI 行为、schema 配置、profile 机制。这三样变了，我们最多改一次模板。

## 5. 升级流程（官方发版时照做）

1. 读官方 CHANGELOG，只看**结构 / 文件命名 / 命令**三类变更，不看文案改动。
2. 判断是否命中 §4 的三个耦合面：
   - 命中 → 改模板 + `check.ps1` 规则 + 本文件版本号；
   - 未命中 → 只更新本文件版本号，不动模板。
3. 若官方新增字段（如 proposal 增加必填块）：**先观察一个版本**，确认稳定后再吸收。
4. 跑 `pwsh scripts/ci.ps1`，全绿后提交，提交信息写明 `upstream: openspec x.y.z`。
5. 每季度主动对齐一次；不自动跟随。

## 6. 若将来安装官方 CLI

- 先关遥测（§1）。
- `openspec init` 会生成它自己的 agent 指令文件（斜杠命令等），**不要覆盖或合并进 `AGENTS.md`**：让它生成到独立文件，`AGENTS.md` 里加一行引用即可（R2：一个变更一套控制器）。
- 用 `openspec validate` 替代/补充 `check.ps1` 的结构检查；两者都过才算通过。
- `openspec update` 升级指令文件时，必须回看本文件 §3，确认扩展没被冲掉。

## 7. 已知偏差（当前）

| # | 偏差 | 影响 | 处置 |
|---|---|---|---|
| 1 | 未安装 CLI | 不能用 `/opsx:*` 命令与 `validate` | 可接受；`check.ps1` 覆盖结构检查 |
| 2 | 多了 `experience.md` / `verify.md` | 官方 `validate` 可能不认（若将来启用） | 视为额外文件，不放入官方 `specs/` 语义内 |
| 3 | 启用了 G0–G5 门禁 | 与官方"fluid"立场不同 | 明确为团队治理叠加层，不改变目录结构 |
