# SDD Template for Android Apps

面向 Android 项目的规格驱动开发模板。它把需求、交互、设计、任务和验收证据放在同一个变更目录里，适用于 Java、Kotlin、View 和 Compose 项目。

把本项目 [`template/` 目录](template/) 里的文件复制到目标仓库根目录。想先看一份填好的规格和验收记录，可以从完整示例开始。变更目录借鉴 OpenSpec 1.15.0，模板通过自带脚本运行。 [完整变更示例](examples/一个填好的变更示例.md) · [OpenSpec 结构说明](template/openspec/UPSTREAM.md)

---

## 1. 它解决什么问题

| 现状 | 结果 |
|---|---|
| 需求只存在于聊天记录、口头、脑子里 | 换个人接手要重新问一遍；AI 每次理解都不一样 |
| AI 写完了说"好了" | 没有证据，review 靠感觉，返工在后期集中爆发 |
| 产品 → 设计 → 开发 靠口头交接 | 交接物是"截图 + 一句说明"，异常态永远没人设计 |
| 新项目只有一句需求 | 不知道从哪开始，要么等文档，要么直接写代码 |

这套模板只做一件事：**把"一次改动"变成一个有范围、有计划、有证据、可追溯的目录。**

---

## 2. 它是什么 / 不是什么

**是**：

- 一套目录约定（`openspec/`）+ 6 份模板 + 13 条规则 + 2 个脚本（结构校验 / 本地 CI）+ 可选的 lint 配置。
- Markdown 模板、PowerShell 校验脚本，以及可选的 Git Hook。

**不是**：

- 不是 Android 工程脚手架（不含 `build.gradle`、不含源码）；
- 不是项目管理工具（不替代 Jira/飞书）；
- 不是远端 CI（不需要 Jenkins/Gitea Actions）；
- 不绑定某个 AI 工具（Codex / Claude Code / DSH / Cursor 都只是"读这些文件的人"）。

---

## 3. 五分钟接入

将 [项目模板](template/) 的内容复制到目标仓库根目录，包含点文件。已有项目先逐项比较，合并 `AGENTS.md`、`.gitignore`、`.gitattributes`、`.editorconfig` 和其他同名文件，保留原规则及其顺序。项目自己的 README 可以链接模板内的使用说明。复制后填写 `openspec/project.md` 第 1 节与第 7 节，以及 `AGENTS.md` 第 6 节。

在 Windows 或 Linux 上安装 PowerShell 7，运行 `pwsh --version` 检查。可选的 Git Hook 需要 Git 2.35 或更新版。以下命令在目标仓库根目录执行，两个平台通用。 [PowerShell 安装文档](https://learn.microsoft.com/powershell/scripting/install/installing-powershell)

```powershell
pwsh -NoProfile -File scripts/check.ps1
pwsh -NoProfile -File scripts/ci.ps1
```

需要把结构检查接入 Git 时，运行 `pwsh -NoProfile -File scripts/install-hooks.ps1`。如果项目已有 Hook 或自定义 `core.hooksPath`，按 [项目模板说明](template/README.md) 合并到实际使用的入口。

项目已有 Gradle Wrapper 时，`ci.ps1` 在 Windows 上调用 `gradlew.bat`，在 Linux 上调用 `gradlew`。文档里直接运行 `./gradlew` 的示例使用 Linux 写法，Windows PowerShell 下可以换成 `.\gradlew.bat`，任务和参数照用。

---

## 4. 目录总览

```text
<你的仓库>/
├── AGENTS.md                       # AI 入口：必读、规则速查、禁止项、汇报格式
├── README.md                       # 仓库说明（模板给的版本，可改）
├── openspec/
│   ├── project.md                  # 宪法：R1–R13 + 强制手段 + 门禁 + 生成规则
│   ├── UPSTREAM.md                 # 与 OpenSpec 官方的对齐记录与升级流程
│   ├── specs/                      # 已固化能力（归档时合并；不预置清单）
│   └── changes/
│       ├── README.md               # 流程、门禁、裁剪、反模式
│       ├── _template/              # 6 份模板，复制后改名使用
│       └── archive/                # 已关闭变更（只读）
├── scripts/
│   ├── check.ps1                   # 结构硬约束（pre-commit 与 CI 共用）
│   ├── ci.ps1                      # 本地 CI：结构 + lint + 单测
│   └── install-hooks.ps1
├── configs/                        # Android Lint / detekt / ktlint 通用配置
└── docs/adr/                       # 架构与流程决策记录（ADR 模板）
```

---

## 5. 13 条规则（一句话版）

| # | 规则 | 强制手段 |
|---|---|---|
| R1 | 一项变更只在 `openspec/changes/<id>/` 记录，别处不许有第二份任务清单 | check.ps1 |
| R2 | 一个变更只有一个控制器，禁止第二套产出 plan/design 的工具 | 人工 |
| R3 | `proposal.md` 齐套前不得开工 | check.ps1 |
| R4 | 验收条件必须可判定（GWT 或命令） | check.ps1 + 评审 |
| R5 | 勾了任务就必须有证据 | check.ps1 |
| R6 | 结论不许自评自过，必须他人复核 | verify.md 签字 |
| R7 | 工件与执行同轮更新，禁止事后补造 | 收尾检查 |
| R8 | 依赖单向，任何模块不得依赖 `:app` | check.ps1 |
| R9 | 三方 SDK 类型不得出现在业务模块公开签名 | 评审 |
| R10 | UI 禁止裸色值 / 裸字号，必须走 token | check.ps1 |
| R11 | UI 必须显式设计异常态（loading/empty/error/offline/权限/无数据） | 模板 + 走查 |
| R12 | 禁 autopilot 自动确认、禁数据外发、门禁必须人签 | 制度 |
| R13 | 生成类内容只出结构、不猜业务；未确认的标 DRAFT | check.ps1 + G0 |

完整版、以及每条"为什么要有它""靠什么拦住"，见 `template/openspec/project.md`。

---

## 6. 一个变更怎么走

```
G0 初始化（首次/生成物） → G1 范围 → G2 交互 → G3 技术
   → 实现（按 wave） → G4 逐波完成 → G5 验收 → 归档 + 复盘
```

**按规模裁剪（关键：裁剪的是篇幅，不是环节）**：

| 规模 | 什么时候用 | 要写什么 |
|---|---|---|
| 轻量 | 单模块、无 UI、≤3 文件 | proposal + tasks + verify |
| 标准 | 有 UI 或对外接口 | + experience + design |
| 重 | 跨模块 / 换基础库 / 协议 / 安全 | 全量 + 独立 review + 回滚方案 |

先看 [一份完整的标准变更样例](examples/一个填好的变更示例.md)。

---

## 7. 只有需求、没有产品/设计文档时怎么办

这正是模板要支持的场景。**不要等文档齐，也不要直接写代码**，按三步走：

1. **变更 #1：把需求变成可判定的范围**（90 分钟）
   产出 1–2 页：范围 / 非目标 / 验收条件（GWT）/ 开放问题。产品、设计、开发同时在场；AI 当提问者和记录者，人拍板。
2. **变更 #2：交互最小闭环**（1–3 天）
   不做全量视觉稿。只做主链路的线框 + 状态机，必要时做一个可点的假数据原型，用来验证"交互是否成立"。
3. **变更 #3：Walking Skeleton**（3–5 天）
   端到端最薄一条链路跑通（能启动、能取数、能显示、能构建），之后才允许并行开 feature 变更。

三步之后，每个 feature 一个变更，模板就进入稳态。

> 完整剧本（五个阶段、需求粒度映射、访谈提纲、延迟决策表、第一个月排期）见
> `template/docs/项目启动指南.md`——它随模板一起复制进项目仓库。

---

## 8. 本地 CI 是什么（不需要服务器）

**CI 的本质不是"服务器"，而是"一条可重复、有退出码、失败即阻断的命令"。** 所以本地完全可以有 CI：

```powershell
pwsh scripts/ci.ps1
```

它做三件事：

1. `scripts/check.ps1` —— 结构校验（变更齐套、条款引用、证据、DRAFT）；
2. `./gradlew lint` —— Android Lint；
3. `./gradlew testDebugUnitTest` —— 单元测试。

任何一步返回非 0 就整体失败（退出码 1）。工程还没建好时会自动跳过 Gradle 步骤，不会误报。

再加一层保险：`pwsh scripts/install-hooks.ps1` 装 pre-commit，提交前自动跑结构校验（只跑快速版）。

将来要接远端流水线时，**不需要改任何东西**：让流水线执行同一条命令即可。这就是"本地 CI 先行"的价值。

---

## 9. lint 到底是什么（概念澄清）

Android 项目的"lint"经常被混为一谈，其实是四种不同的东西：

| 工具 | 查什么 | 是否需要写规则 | 建议 |
|---|---|---|---|
| **Android Lint**（AGP 内置） | Android 专属：资源、API 级别、权限、性能、无障碍 | 否，规则内置，只调严重级别 | 必用，配置见 `configs/lint.xml` |
| **ktlint** | 代码格式与少量风格 | 否 | 强烈建议，配合 `.editorconfig` |
| **detekt** | Kotlin 代码异味：复杂度、长函数、潜在 bug | 否，有默认规则 | 建议，配置见 `configs/detekt.yml` |
| **自定义 lint** | 你团队自己的架构约束（如"禁止裸色值""SDK 类型不许出现在公开签名"） | **是，要自己写 Detector / 规则** | 初期**不要做**，用评审 + 简单脚本代替 |

结论：**先跑通前三样就够用了。** "自定义 lint"不是语法检查，而是"自己写检查规则"，成本高、收益慢；本模板里的 `check.ps1` 就是"轻量自定义规则"的替代品——用脚本扫裸色值、反向依赖，比写 Lint Detector 便宜得多。

接法（含 `build.gradle.kts` 片段与版本说明）见 `template/configs/gradle-snippets.md`。

---

## 10. 官方升级了怎么办

我们只依赖官方的三样东西：`openspec/` 目录名、变更目录里的文件名、归档路径形状。
**不依赖**它的 CLI、命令语义、schema——所以官方发版对我们的影响面很小。

升级流程写在 `template/openspec/UPSTREAM.md` §5：读 CHANGELOG → 判断是否命中耦合面 → 命中才改模板 → 跑 `ci.ps1` → 记版本号。每季度主动对齐一次，不自动跟随。

---

## 11. 验证模板本身是好的

```powershell
cd template
pwsh scripts/check.ps1
```

预期输出：`== 结果: 0 个错误 / 0 个警告 ==`。

---

## 12. 已知边界

| 边界 | 说明 |
|---|---|
| 脚本是 PowerShell | 自动检查使用 PowerShell 7（`pwsh`）。Windows、macOS 和 Linux 均可使用 PowerShell 7 |
| 不含 Gradle 工程 | 模板只提供流程与检查，工程骨架由各项目自己建 |
| 单人项目 | 同样适用；G5 可以让另一位同事或另一个独立 AI 会话复核（R6 的目的是"换一双眼睛"） |
| 不要叠第二套工具 | 如果团队里有人用别的 SDD 工具，规定"同一变更只用这一套"（R2），否则状态会打架 |
| 规则不是越多越好 | 13 条已经接近小团队上限；新增条款前先问"它的强制手段是什么"，答不上来就别加 |

---

## 13. 文件清单

| 文件 | 作用 |
|---|---|
| `template/AGENTS.md` | AI 入口：必做步骤、规则速查、禁止项、汇报格式 |
| `template/openspec/project.md` | 宪法：13 条规则 + 强制手段 + 门禁 + 生成规则 |
| `template/openspec/UPSTREAM.md` | 与 OpenSpec 官方的对齐、差异、升级流程 |
| `template/openspec/specs/README.md` | 事实层规则（不预置能力清单） |
| `template/openspec/changes/README.md` | 变更流程、门禁、裁剪、反模式 |
| `template/openspec/changes/_template/*` | 6 份模板：proposal / specs / experience / design / tasks / verify |
| `template/scripts/check.ps1` | 结构硬约束（核心脚本） |
| `template/scripts/ci.ps1` | 本地 CI |
| `template/scripts/install-hooks.ps1` + `template/scripts/hooks/pre-commit` | 提交前自动校验 |
| `template/configs/lint.xml` | Android Lint 配置 |
| `template/configs/detekt.yml` | detekt 配置 |
| `template/configs/ktlint.editorconfig` | ktlint 格式规则 |
| `template/configs/gradle-snippets.md` | 三者接入 Gradle 的方法 |
| `template/docs/adr/0000-adr-template.md` | 决策记录模板 |
| `examples/一个填好的变更示例.md` | 完整样例（看这个最快理解） |

---

## 14. 一句话

> **模板不是让别人多写文档，而是让"这次改动到底算不算完成"有一个所有人都认的答案。**
