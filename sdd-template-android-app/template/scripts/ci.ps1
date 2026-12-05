#requires -Version 7.0
<#
  scripts/ci.ps1 — 本地 CI：一条命令跑完所有可自动化的检查

  定位：不需要任何远端流水线、不需要安装 Jenkins/Gitea Actions。
        "CI"在本地 = 可重复、有退出码、失败即阻断。

  用法：
      pwsh scripts/ci.ps1                 全量（结构 + 静态 + 单测）
      pwsh scripts/ci.ps1 -SkipGradle     只跑结构校验（工程未就绪时用）
      pwsh scripts/ci.ps1 -SkipTests      跳过单元测试
      pwsh scripts/ci.ps1 -Tasks "lint testDebugUnitTest"

  退出码：0 = 全部通过；1 = 有步骤失败
#>
[CmdletBinding()]
param(
    [switch]$SkipGradle,
    [switch]$SkipTests,
    [string]$Tasks = ''
)

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

$results = New-Object System.Collections.ArrayList
function Record([string]$name, [int]$code) {
    [void]$results.Add([pscustomobject]@{ Step = $name; Code = $code; Ok = ($code -eq 0) })
}

# ---------------------------------------------------------------- 1. 结构校验（始终执行）
Write-Host "`n[1/2] SDD 结构校验" -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'check.ps1')
Record '结构校验 (check.ps1)' $LASTEXITCODE

# ---------------------------------------------------------------- 2. Gradle（工程就绪后）
$gradlew = $null
$wrapper = Join-Path $root $(if ($IsWindows) { 'gradlew.bat' } else { 'gradlew' })
if (Test-Path -LiteralPath $wrapper -PathType Leaf) { $gradlew = $wrapper }

if ($SkipGradle) {
    Write-Host "`n[2/2] Gradle 检查：已跳过（-SkipGradle）" -ForegroundColor DarkGray
} elseif (-not $gradlew) {
    Write-Host "`n[2/2] Gradle 检查：跳过（未找到 gradlew，工程骨架尚未创建）" -ForegroundColor DarkGray
} else {
    $taskList = if ($Tasks.Trim()) { $Tasks.Trim() -split '\s+' }
        elseif ($SkipTests) { 'lint' }
        else { 'lint', 'testDebugUnitTest' }
    Write-Host "`n[2/2] Gradle：$taskList" -ForegroundColor Cyan
    if ($IsWindows) {
        & $gradlew @taskList --console=plain
    } else {
        & sh $gradlew @taskList --console=plain
    }
    $startedSuccessfully = $?
    $gradleCode = $LASTEXITCODE
    if (-not $startedSuccessfully -and -not $gradleCode) { $gradleCode = 1 }
    Record "Gradle ($taskList)" $gradleCode
}

# ---------------------------------------------------------------- 汇总
Write-Host "`n== 本地 CI 汇总 ==" -ForegroundColor Cyan
foreach ($r in $results) {
    $mark = if ($r.Ok) { 'PASS' } else { 'FAIL' }
    $color = if ($r.Ok) { 'Green' } else { 'Red' }
    Write-Host ("  [{0}] {1}" -f $mark, $r.Step) -ForegroundColor $color
}

$failed = @($results | Where-Object { -not $_.Ok })
Pop-Location
if ($failed.Count -gt 0) {
    Write-Host ("`n结果：{0} 个步骤失败，阻断。" -f $failed.Count) -ForegroundColor Red
    exit 1
}
Write-Host "`n结果：全部通过。" -ForegroundColor Green
exit 0
