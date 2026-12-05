#requires -Version 7.0
# 安装本项目的结构检查 Hook。

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $gitRoot = & git rev-parse --path-format=absolute --show-toplevel 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $gitRoot) {
        throw '请先在项目根目录初始化 Git。'
    }
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    if (-not [string]::Equals([System.IO.Path]::GetFullPath($gitRoot), $root, $comparison)) {
        throw '请先在项目根目录初始化 Git。'
    }

    & git config --get core.hooksPath | Out-Null
    if ($LASTEXITCODE -eq 0) {
        throw '已有 core.hooksPath。请按 README 把结构检查接入现有 Hook。'
    }
    if ($LASTEXITCODE -ne 1) {
        throw '无法读取 Git Hook 配置。'
    }
    $hookDir = & git rev-parse --path-format=absolute --git-path hooks
    if ($LASTEXITCODE -ne 0 -or -not $hookDir) {
        throw '无法定位 Git Hook 目录。'
    }

    $src = Join-Path $PSScriptRoot 'hooks/pre-commit'
    $dst = Join-Path $hookDir 'pre-commit'
    if (Test-Path -LiteralPath $dst) {
        $current = Get-Item -LiteralPath $dst -Force
        if ($current.LinkType -or $current.PSIsContainer -or
            (Get-FileHash -LiteralPath $src).Hash -ne (Get-FileHash -LiteralPath $dst).Hash) {
            throw '已有 pre-commit。请按 README 合并两道检查。'
        }
    } else {
        New-Item -ItemType Directory -Path $hookDir -Force | Out-Null
        [System.IO.File]::Copy($src, $dst)
    }

    if (-not $IsWindows) {
        & chmod +x -- $dst
        if ($LASTEXITCODE -ne 0) { throw '无法设置 pre-commit 的执行权限。' }
    }
    Write-Host '已启用提交前结构检查。' -ForegroundColor Green
} finally {
    Pop-Location
}
