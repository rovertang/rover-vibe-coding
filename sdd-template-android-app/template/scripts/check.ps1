#requires -Version 7.0
<#
  scripts/check.ps1 — SDD 结构校验（L1 层硬约束）

  定位：只检查"可判定"的东西。不可判定的条款留给人工门禁（见 openspec/project.md R1–R13）。
  用法：
      pwsh scripts/check.ps1          全量检查（含代码扫描）
      pwsh scripts/check.ps1 -Quick   跳过代码扫描（pre-commit 用）
  退出码：0 = 通过（允许有警告）；1 = 存在错误，应阻断提交 / CI
#>
[CmdletBinding()]
param([switch]$Quick)

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

$errs = New-Object System.Collections.ArrayList
$warns = New-Object System.Collections.ArrayList

function Add-Err([string]$m) { [void]$errs.Add($m) }
function Add-Warn([string]$m) { [void]$warns.Add($m) }

function Read-Text([string]$p) {
    if (Test-Path -LiteralPath $p) { return (Get-Content -LiteralPath $p -Raw -Encoding UTF8) }
    return ''
}

function Relative-Path([string]$p) {
    return [System.IO.Path]::GetRelativePath($root, $p)
}

Write-Host '== SDD 结构校验 ==' -ForegroundColor Cyan

# ---------------------------------------------------------------- 1. 必需文件
$required = @(
    'AGENTS.md',
    'openspec/project.md',
    'openspec/UPSTREAM.md',
    'openspec/changes/README.md',
    'openspec/changes/_template/proposal.md',
    'openspec/changes/_template/experience.md',
    'openspec/changes/_template/design.md',
    'openspec/changes/_template/tasks.md',
    'openspec/changes/_template/verify.md',
    'scripts/check.ps1',
    'scripts/ci.ps1'
)
foreach ($f in $required) {
    if (-not (Test-Path -LiteralPath $f)) { Add-Err "缺少必需文件: $f" }
}

# ---------------------------------------------------------------- 2. 条款定义
$project = Read-Text 'openspec/project.md'
$defined = @{}
foreach ($m in [regex]::Matches($project, '(?m)^\|\s*(R\d{1,2})\s*\|')) {
    $defined[$m.Groups[1].Value] = $true
}
if ($defined.Count -eq 0) {
    Add-Err 'project.md 未解析到条款定义（期望表格行形如 "| R1 | ... |"）'
} else {
    $ids = $defined.Keys | Sort-Object { [int]($_ -replace 'R', '') }
    Write-Host ("   条款定义: {0} 条  {1}" -f $defined.Count, ($ids -join ' ')) -ForegroundColor DarkGray
}

# ---------------------------------------------------------------- 3. 入口文件引用完整性
$agents = Read-Text 'AGENTS.md'
foreach ($m in [regex]::Matches($agents, '\bR\d{1,2}\b')) {
    if (-not $defined.ContainsKey($m.Value)) {
        Add-Warn "AGENTS.md 引用了未定义条款: $($m.Value)"
    }
}

# ---------------------------------------------------------------- 4. 活跃变更
$changesDir = 'openspec/changes'
$active = @()
if (Test-Path -LiteralPath $changesDir) {
    $active = @(Get-ChildItem -LiteralPath $changesDir -Directory |
        Where-Object { $_.Name -ne '_template' -and $_.Name -ne 'archive' })
}
if ($active.Count -eq 0) {
    Write-Host '   活跃变更: 0（骨架阶段，正常）' -ForegroundColor DarkGray
} else {
    Write-Host ("   活跃变更: {0}" -f $active.Count) -ForegroundColor DarkGray
}

# ---------------------------------------------------------------- 4.5 DRAFT 清单（R13）
$draftCandidates = @()
if (Test-Path -LiteralPath 'openspec/specs') {
    $draftCandidates += @(Get-ChildItem -LiteralPath 'openspec/specs' -Recurse -File -Filter '*.md')
}
foreach ($c in $active) {
    $draftCandidates += @(Get-ChildItem -LiteralPath $c.FullName -Recurse -File -Filter '*.md')
}
$drafts = @($draftCandidates | Where-Object {
    (Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8) -match '状态：\s*DRAFT'
})
foreach ($d in $drafts) {
    Add-Warn ("DRAFT 待确认: {0}（G0 未过，不得作为实现依据）" -f (Relative-Path $d.FullName))
}
if ($drafts.Count -eq 0) {
    Write-Host '   DRAFT: 0' -ForegroundColor DarkGray
} else {
    Write-Host ("   DRAFT: {0}" -f $drafts.Count) -ForegroundColor Yellow
}

$HDR = '(?im)^#{2,3}\s*(?:\d+[\.\)]\s*)?'

foreach ($c in $active) {
    $id = $c.Name
    Write-Host ("   - 检查 [{0}]" -f $id)

    if ($id -notmatch '^\d{4}-\d{2}-\d{2}-[a-z0-9][a-z0-9-]*$') {
        Add-Err "[$id] 目录命名不合规，期望 YYYY-MM-DD-kebab-case（R1）"
    }

    foreach ($f in @('proposal.md', 'tasks.md', 'verify.md')) {
        if (-not (Test-Path -LiteralPath (Join-Path $c.FullName $f))) {
            Add-Err "[$id] 缺少 $f（R3/R5）"
        }
    }

    $prop = Read-Text (Join-Path $c.FullName 'proposal.md')
    $exp = Read-Text (Join-Path $c.FullName 'experience.md')
    $des = Read-Text (Join-Path $c.FullName 'design.md')
    $tsk = Read-Text (Join-Path $c.FullName 'tasks.md')
    $ver = Read-Text (Join-Path $c.FullName 'verify.md')

    # 4.1 条款引用（R3）
    if ($prop) {
        $refs = @([regex]::Matches($prop, '\bR\d{1,2}\b') | ForEach-Object { $_.Value } | Sort-Object -Unique)
        if ($refs.Count -eq 0) {
            Add-Err "[$id] proposal.md 未引用任何条款编号（R3）"
        }
        foreach ($r in $refs) {
            if (-not $defined.ContainsKey($r)) { Add-Err "[$id] proposal.md 引用了未定义条款 $r" }
        }
    }

    # 4.2 proposal 必备章节（R4）
    if ($prop) {
        foreach ($sectionName in @('范围', '非目标', '验收条件')) {
            if ($prop -notmatch ($HDR + $sectionName)) { Add-Err "[$id] proposal.md 缺少章节：$sectionName（R4）" }
        }
        if ($prop -match '产品：＿') { Add-Warn "[$id] G1 范围门禁未签字（R12）" }
    }

    # 4.3 规模判定 + 交互规格（R11）
    $scale = ''
    $ms = [regex]::Match($prop, '(?m)^\|\s*规模\s*\|\s*([^|\r\n]+)\|')
    if ($ms.Success) { $scale = $ms.Groups[1].Value.Trim() }
    $isHeavy = $false
    if ($scale -match '轻量\s*[\/／]\s*标准') {
        Add-Warn "[$id] proposal.md 的规模字段仍是模板占位，请选择：轻量 / 标准 / 重"
    } elseif ($scale -match '重') { $isHeavy = $true }
    elseif ($scale -match '标准') { $isHeavy = $true }
    elseif ($scale -match '轻量') { $isHeavy = $false }
    else { Add-Warn "[$id] proposal.md 的规模字段为空（R3）" }

    if ($isHeavy -and $exp) {
        if ($exp -notmatch ($HDR + '(状态矩阵|状态)')) { Add-Warn "[$id] experience.md 缺少状态矩阵（R11）" }
        if ($exp -match '设计\s*/\s*UX：＿') { Add-Warn "[$id] G2 交互门禁未签字（R12）" }
    }
    if ($isHeavy -and -not $exp) { Add-Warn "[$id] 标准/重变更缺 experience.md（R11）" }
    if ($isHeavy -and -not $des) { Add-Warn "[$id] 标准/重变更缺 design.md（R8/R9）" }
    if ($des -and $des -match '开发\s*/\s*架构：＿') { Add-Warn "[$id] G3 技术门禁未签字（R12）" }

    # 4.4 任务必须有验收命令（R4）
    $taskLines = [regex]::Matches($tsk, '(?m)^\s*[-*]\s*\[[ xX]\]\s*(.+)$')
    $done = 0
    foreach ($t in $taskLines) {
        if ($t.Value -match '\[[xX]\]') { $done++ }
        if ($t.Groups[1].Value -notmatch '验收命令') {
            $snippet = $t.Groups[1].Value.Trim()
            if ($snippet.Length -gt 40) { $snippet = $snippet.Substring(0, 40) }
            Add-Warn ("[{0}] 任务缺少验收命令：{1}" -f $id, $snippet)
        }
    }

    # 4.5 完成 ⇔ 证据（R5）
    if ($done -gt 0) {
        if (-not $ver) {
            Add-Err "[$id] 有 $done 项已完成任务，但没有 verify.md（R5）"
        } elseif ($ver -notmatch ($HDR + '(证据|Evidence)')) {
            Add-Err "[$id] verify.md 缺少「证据 / Evidence」章节（R5）"
        }
    }

    # 4.6 verify 结构与签字（R5/R6）
    if ($ver) {
        if ($ver -notmatch ($HDR + '(结论|Result)')) { Add-Err "[$id] verify.md 缺少「结论 / Result」章节（R5）" }
        if ($ver -notmatch 'PASS|FAIL|通过|不通过') { Add-Warn "[$id] verify.md 未见 PASS/FAIL 结论" }
        if ($ver -notmatch '复核人') { Add-Warn "[$id] verify.md 未见复核人（R6）" }
        elseif ($ver -match '复核人[^\r\n]*＿') { Add-Warn "[$id] 复核人未签字（R6）" }
    }
}

# ---------------------------------------------------------------- 5. 归档变更
$archiveDir = Join-Path $changesDir 'archive'
$archived = @()
if (Test-Path -LiteralPath $archiveDir) {
    $archived = @(Get-ChildItem -LiteralPath $archiveDir -Directory)
}
foreach ($a in $archived) {
    $v = Read-Text (Join-Path $a.FullName 'verify.md')
    if (-not $v) {
        Add-Err "[archive/$($a.Name)] 归档变更缺少 verify.md（R5/R7）"
    } elseif ($v -notmatch 'PASS') {
        Add-Warn "[archive/$($a.Name)] 归档 verify 未见 PASS 结论"
    }
}
if ($archived.Count -gt 0) { Write-Host ("   归档变更: {0}" -f $archived.Count) -ForegroundColor DarkGray }

# ---------------------------------------------------------------- 6. 代码扫描（-Quick 跳过）
if (-not $Quick) {
    $skipRe = '(^|[\\/])(build|\.gradle|\.git|openspec|docs|scripts|configs|temp)([\\/]|$)'

    # 6.1 R8：非 app 模块不得依赖 :app
    $buildFiles = @(Get-ChildItem -Path . -Recurse -File -Include 'build.gradle', 'build.gradle.kts' -ErrorAction SilentlyContinue |
        Where-Object { (Relative-Path $_.FullName) -notmatch $skipRe })
    $r8 = 0
    foreach ($b in $buildFiles) {
        $modName = Split-Path (Split-Path $b.FullName -Parent) -Leaf
        if ($modName -eq 'app') { continue }
        if ((Read-Text $b.FullName) -match 'project\(\s*["'']:app["'']\s*\)') {
            $r8++
            Add-Warn ("R8: 模块 {0} 依赖了 :app（确认是否 benchmark 等特例）" -f $modName)
        }
    }

    # 6.2 R10：裸色值
    $ktFiles = @(Get-ChildItem -Path . -Recurse -File -Filter '*.kt' -ErrorAction SilentlyContinue |
        Where-Object { (Relative-Path $_.FullName) -notmatch $skipRe })
    $bareCount = 0
    foreach ($f in $ktFiles) {
        $lines = @(Get-Content -LiteralPath $f.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match 'Color\(\s*0x[0-9A-Fa-f]{6,8}\s*\)' -or $lines[$i] -match 'Color\.(Red|Green|Blue|Black|White)\b') {
                $bareCount++
                if ($bareCount -le 20) {
                    $rel = Relative-Path $f.FullName
                    Add-Warn ("R10 裸色值: {0}:{1}" -f $rel, ($i + 1))
                }
            }
        }
    }
    if ($bareCount -gt 20) { Add-Warn ("R10 裸色值共 {0} 处（仅列前 20）" -f $bareCount) }

    Write-Host ("   代码扫描: {0} 个 build 文件 / {1} 个 kt 文件 / {2} 处裸值 / {3} 处反向依赖" -f $buildFiles.Count, $ktFiles.Count, $bareCount, $r8) -ForegroundColor DarkGray
}

# ---------------------------------------------------------------- 汇总
Write-Host ''
foreach ($w in $warns) { Write-Host "WARN   $w" -ForegroundColor Yellow }
foreach ($e in $errs) { Write-Host "ERROR  $e" -ForegroundColor Red }
$color = if ($errs.Count -gt 0) { 'Red' } else { 'Green' }
Write-Host ("== 结果: {0} 个错误 / {1} 个警告 ==" -f $errs.Count, $warns.Count) -ForegroundColor $color

Pop-Location
if ($errs.Count -gt 0) { exit 1 }
exit 0
