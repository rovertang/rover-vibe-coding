# 变更流程（changes/README.md）

> 一个变更 = 一次可评审的承诺。一个变更 = 一个目录 = 一个事实源（R1）。
> 流程可以被裁剪，但**结论和证据不能消失**（§5）。

---

## 1. 目录结构

```
openspec/changes/
  _template/            ← 模板，复制后改名使用
  <YYYY-MM-DD>-<kebab>/ ← 活跃变更
  archive/<YYYY-MM-DD>-<kebab>/  ← 已关闭变更（保留原样，不删不改）
```

单个变更目录（与 OpenSpec 1.15 对齐，`experience.md` / `verify.md` 是本模板扩展）：

```
<YYYY-MM-DD>-<kebab>/
  proposal.md           ← 官方：为什么做、改什么
  specs/                ← 官方：需求增量（ADDED / MODIFIED），按能力分目录
  design.md             ← 官方：技术方案
  tasks.md              ← 官方：实施清单
  experience.md         ← 扩展：交互 / 状态矩阵 / 视觉约束
  verify.md             ← 扩展：命令 + 证据 + 签字
```

结构对照与升级方式见 [`../UPSTREAM.md`](../UPSTREAM.md)。**不要改官方文件名与归档路径形状**，否则将来接入官方 CLI 会冲突。

## 2. 新建一个变更

```powershell
Copy-Item -Recurse openspec/changes/_template openspec/changes/2026-01-01-my-change
```

命名：`YYYY-MM-DD-` + 小写 kebab-case，描述**交付结果**而不是动作。

- ✅ `2026-01-01-settings-dark-mode`
- ❌ `2026-01-01-fix-bug` / `2026-01-01-work`

## 3. 文件与签字人

| 文件 | 谁主笔 | 谁签（门禁） | 必须回答的问题 |
|---|---|---|---|
| `proposal.md` | 产品（AI 可起草） | 产品 → **G1** | 为什么做？范围到哪？什么不做？怎样算完成？ |
| `specs/<capability>/spec.md` | 产品 + 开发 | 产品 → **G1** | 需求怎么断言？场景怎么触发？ |
| `experience.md` | 设计（AI 可起草） | 设计/UX → **G2** | 哪些页面？哪些状态？交互怎么走？约束有没有冲突？ |
| `design.md` | 开发（AI 可起草） | 开发/架构 → **G3** | 接口是什么？影响哪些模块？失败/降级怎么办？ |
| `tasks.md` | 开发 | 开发 → **G4** | 拆成几个 wave？每波完成标准是什么？验收命令是什么？ |
| `verify.md` | 实现者整理，**非实现者签** | 产品+设计 → **G5** | 证据在哪？条款对上了吗？结论 PASS 还是 FAIL？ |

## 4. 执行顺序（不可跳步）

```
G1 范围 → G2 交互 → G3 技术 → 实现（按 wave） → G4 逐波完成 → G5 验收 → 归档 + 复盘
```

- 轻量变更：G2/G3 可合并为一次简短确认，但**不取消**。
- 任何一门未过，**不得进入下一阶段**；返工回到本层，不跨层堆积。

## 5. 裁剪规则

| 规模 | 必需文件 |
|---|---|
| 轻量（单模块、无 UI、≤3 文件） | `proposal.md` + `tasks.md` + `verify.md` |
| 标准（有 UI 或对外接口） | + `experience.md` + `design.md` |
| 重（跨模块 / 换基础库 / 协议 / 安全） | 全量 + 独立 review 回执 + 回滚方案 |

**裁剪的是篇幅，不是环节。** 小改动也要有"结论 + 证据"。

## 6. wave 与任务

- 一个 wave = 一次可独立验证的交付切片，**垂直切片优先**（能端到端跑通），不要横向分层。
- 每个 task 必须有**验收命令**（R4）；没有验收命令的 task 不许写。
- 任务完成即勾选，当轮写入 `verify.md` 证据，**不做事后补造**（R7）。

## 7. 归档

```powershell
Move-Item openspec/changes/<id> openspec/changes/archive/<id>
```

归档前检查：

- [ ] `verify.md` 结论为 PASS，签字齐全（R6）
- [ ] 该变更产生的稳定规格已合并进 `openspec/specs/`（如有）
- [ ] 复盘写明：踩到的坑、返工原因、下次如何更早发现
- [ ] `pwsh scripts/check.ps1` 通过

## 8. 常见反模式

| 反模式 | 后果 | 正确做法 |
|---|---|---|
| 先写代码，回头补 proposal | 规格变成"实现了什么"的事后描述，失去约束力 | 先 proposal，哪怕只有 10 行 |
| 一次变更塞 5 个 feature | 无法评审、无法回滚、无法定位返工 | 拆变更，一个承诺一件事 |
| verify 写"已验证通过" | 等于没证据（R5） | 贴命令 + 关键输出 / 截图路径 |
| 自己写自己签 | 门禁失效（R6） | 另一个人或另一个独立会话复核 |
| 把详细设计写进 proposal | 产品看不懂，开发嫌重复 | 分层：proposal 说做什么，design 说怎么做 |
| 归档后改历史 | 追溯链断裂 | 归档只读；新问题开新变更 |
| 用 AI 一句话生成全套文档 | 看起来完整，实际全是猜测（R13） | 只生成结构，业务内容由人确认 |
