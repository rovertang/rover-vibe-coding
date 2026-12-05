# specs/<capability>/spec.md — 需求增量模板

> 本文件属于**变更内的需求增量**（官方结构），不是 `openspec/specs/` 下的当前事实。
> 复制到 `changes/<YYYY-MM-DD>-<id>/specs/<capability>/spec.md`，把 `<capability>` 换成真实能力名。
>
> 状态：DRAFT（待人工确认，YYYY-MM-DD）

## ADDED Requirements

### Requirement: <需求名称，一句话>

<用 SHALL 描述系统必须做到什么。一条需求只讲一个可验证的行为。>

#### Scenario: <场景名称>
- **WHEN** <触发条件 / 输入>
- **THEN** <可观察的结果>

#### Scenario: <异常场景>
- **WHEN** <异常条件：无网 / 无权限 / 超时 / 空数据>
- **THEN** <系统表现，必须可观察>

## MODIFIED Requirements

<!-- 如果本次是修改既有能力，写在这里；否则删除本节。 -->

### Requirement: <被修改的需求名称>

<修改后的完整描述。>

#### Scenario: <场景名称>
- **WHEN** <…>
- **THEN** <…>

## REMOVED Requirements

<!-- 如果本次移除了既有能力，写在这里；否则删除本节。 -->

### Requirement: <被移除的需求名称>

**Reason**: <为什么移除>
