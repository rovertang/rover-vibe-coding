# AGENTS.md — Android APP 通用开发规范（SDD 简版）

> **本文件是入口，不是法规全文。** 法规全文在 `openspec/project.md`（条款 R1–R13）。冲突时以 `openspec/project.md` 为准。
> 本文件引用的每个 `R?` 编号都必须在该文件中存在，`scripts/check.ps1` 会校验。
> 模板说明见包根目录 `README.md`；与 OpenSpec 官方的对齐见 `openspec/UPSTREAM.md`。

---

## 0. 开工前必做（每个会话、每个新任务）

1. 读 `openspec/project.md`，确认本次变更触碰哪几条 R 条款。
2. 读 `openspec/changes/README.md`，确认变更目录结构与门禁。
3. 确认当前变更 ID：`openspec/changes/<YYYY-MM-DD>-<kebab-case>/`；没有就先建目录、先写 `proposal.md`。
4. 若存在 `状态：DRAFT` 的文件，先走 G0 确认，不得把 DRAFT 当事实引用。
5. 跑一次 `pwsh scripts/check.ps1`，确认基线是绿的。

> 顺序不能反：**先有变更，再写代码。** 没有变更目录的改动，视为流程外改动。

---

## 1. 硬规则速查

| 编号 | 一句话 | 强制手段 |
|---|---|---|
| R1 | 一项变更的全部规格/计划/证据只登记在 `openspec/changes/<id>/`，别处不得维护第二份任务清单 | check.ps1 + 评审 |
| R2 | 一个变更只允许一套流程控制器；禁用会产出 plan/design/归档工件的第二套工具 | 模板引用 + 人工 |
| R3 | `proposal.md` 齐套之前不得进入实现 | check.ps1 |
| R4 | 验收条件必须可判定（GWT 或可执行命令），"流畅/美观/稳定"不算 | 评审 + 模板必填 |
| R5 | `tasks.md` 任一 `- [x]` 必须在 `verify.md` 有证据 | check.ps1 |
| R6 | 完成结论不得自评自过，须由非实现者复核签字 | verify.md 签字行 |
| R7 | 工件与执行同轮更新，禁止事后补造 | wave 收尾检查 |
| R8 | 依赖单向：app → feature → core → 三方 SDK；**任何模块不得依赖 `:app`** | Gradle/CI 检查 |
| R9 | 三方 SDK 类型不得出现在业务模块（ViewModel/Repository 接口）的公开签名中，边界处做领域模型映射 | 评审 + 脚本扫描 |
| R10 | UI 禁止裸值：颜色/字号/圆角/间距/图标尺寸必须走 token | 静态扫描 |
| R11 | UI 必须显式覆盖适用状态：loading / empty / error / offline / 权限受限 / 无数据 | experience.md 模板 + 走查 |
| R12 | 禁止 autopilot 自动确认门禁；禁止代码/日志/上下文未审批外发；门禁必须人签字 | 制度 + 工具配置 |
| R13 | 生成类内容只出结构、不虚构业务事实；推断标〔推断〕并进待确认清单；未确认的生成物标 `状态：DRAFT` | check.ps1 列 DRAFT + G0 门禁 |

---

## 2. 禁止事项（出现即打回）

- 禁止 autopilot / 自动确认任何门禁（R12）
- 禁止把代码、日志、仓库上下文发到外部服务（R12）
- 禁止跳过 `verify.md` 直接标记任务完成（R5）
- 禁止在 `openspec/changes/` 之外另建 task list、spec、进度表（R1）
- 禁止引入会产出 `plan.md` / `design.md` / 归档动作的第二套流程插件（R2）
- 禁止在初始化/生成文档里虚构能力清单、模块划分、接口名、设备参数（R13）
- 禁止把 `状态：DRAFT` 的内容当事实引用，或跳过 G0 直接开工（R13）

---

## 3. 常用命令

```powershell
pwsh scripts/check.ps1          # 结构校验（提交前必跑）
pwsh scripts/check.ps1 -Quick   # 跳过代码扫描，快速跑
pwsh scripts/ci.ps1             # 本地 CI：结构 + lint + 单测
pwsh scripts/install-hooks.ps1  # 可选：安装结构检查 Hook

./gradlew testDebugUnitTest     # 单元测试
./gradlew lint assembleDebug    # 静态检查 + 构建
```

---

## 4. 目录地图

```
AGENTS.md                 ← 本文件：入口、速查、禁止项、汇报格式
openspec/
  project.md              ← 宪法：R1–R13 + 强制手段 + 生成规则
  UPSTREAM.md             ← 与 OpenSpec 官方的对齐记录与升级流程
  specs/                  ← 已固化能力（归档时合并，不预置清单）
  changes/
    README.md             ← 流程、门禁、裁剪规则
    _template/            ← 模板（复制使用）
    <YYYY-MM-DD>-<id>/    ← 一个变更 = 一次可评审的承诺
    archive/              ← 已关闭变更
scripts/
  check.ps1               ← 结构硬约束（CI 与 pre-commit 共用）
  ci.ps1                  ← 本地 CI（结构 + lint + 单测）
  install-hooks.ps1
configs/                  ← lint / detekt / ktlint 通用配置
docs/adr/                 ← 架构与流程决策记录
```

---

## 4.1 生成与初始化规则（R13，细则见 `project.md` §8）

- 只生成结构，不生成业务：目录、模板、占位符、检查规则可以写；**能力清单、模块划分、接口名、设备参数不许猜**。
- 内容分三档：确定 / 〔推断〕 / TBD。推断必须标注并进入待确认清单。
- 未经人确认的生成物，文件头写 `> 状态：DRAFT（待人工确认，YYYY-MM-DD）`；确认后改为 `状态：已确认（日期，确认人）`。
- 生成前先问这 5 个问题（问不到就留空）：交付物形态、仓库形态、角色签字人、验证能力、不可协商约束。

---

## 5. 完成任务时的汇报格式（强制）

每个任务收尾必须给出：

1. **做了什么**：改了哪些文件（路径）
2. **对应条款**：本次涉及的 `R?`
3. **验证**：跑了什么命令，贴关键输出行；UI 类给截图路径
4. **未完成/风险**：如实写，禁止用"应该可以了"收尾（R5）

---

## 6. 待确认（TBD，复制到新项目后先填）

- 项目名 / 包名 / 最低 SDK / 目标 SDK
- 模块划分（app / feature / core …）
- 五道门禁的签字人名单
- 验证能力：单测覆盖要求、能否上真机、是否需要截图比对
- 是否使用 Compose、是否多模块、是否多 flavor
