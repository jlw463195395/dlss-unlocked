# ============================================================================
#  DLSS Unlocked 一键安装脚本（简体中文）
#  用法：
#    powershell -ExecutionPolicy Bypass -File .\install-zh.ps1 -GameDir "D:\Games\XXX\bin\x64"
#    powershell -ExecutionPolicy Bypass -File .\install-zh.ps1 -GameDir "..." -DllName version.dll
#    powershell -ExecutionPolicy Bypass -File .\install-zh.ps1 -GameDir "..." -Uninstall
#
#  说明：
#   - 会先检查目标目录里有没有游戏 exe，没有就报错退出（防止装错目录）
#   - 已有的 dxgi.dll / version.dll 会备份成 *.bak-时间戳，不覆盖
#   - 只复制文件，不改注册表、不改游戏本身
# ============================================================================
param(
    [Parameter(Mandatory = $true)][string]$GameDir,
    [string]$DllName = 'dxgi.dll',
    [switch]$Uninstall,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path (Join-Path $src 'dxgi.dll'))) {
    # 允许从仓库根目录运行
    $src = $PSScriptRoot
}
if (-not (Test-Path (Join-Path $src 'dxgi.dll'))) {
    throw "找不到 dxgi.dll：请把本脚本放在解压后的 DLSS Unlocked 目录里运行"
}
if (-not (Test-Path $GameDir)) { throw "游戏目录不存在：$GameDir" }

$exes = Get-ChildItem $GameDir -Filter *.exe -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notmatch '^(unins|setup|vcredist|dxsetup|UnityCrashHandler)' }
if (-not $exes -and -not $Force) {
    throw "这个目录里没有找到游戏 exe：$GameDir`n如果确定要装，加 -Force"
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$files = @('OptiScaler.ini', 'nvngx.dll_dlssnr.dll', 'nvngx_dlssnr.dll')
$dirs = @('OptiScaler', 'REPatch', 'Licenses')

if ($Uninstall) {
    Write-Host "== 卸载 ==" -ForegroundColor Yellow
    foreach ($f in $files) {
        $p = Join-Path $GameDir $f
        if (Test-Path $p) { Remove-Item $p -Force; Write-Host "  删除 $f" }
    }
    foreach ($d in $dirs) {
        $p = Join-Path $GameDir $d
        if (Test-Path $p) { Remove-Item $p -Recurse -Force; Write-Host "  删除 $d\" }
    }
    foreach ($n in @($DllName, 'dxgi.dll', 'version.dll')) {
        $p = Join-Path $GameDir $n
        if (Test-Path $p) { Remove-Item $p -Force; Write-Host "  删除 $n" }
    }
    $bak = Get-ChildItem $GameDir -Filter '*.bak-*' -File -ErrorAction SilentlyContinue |
           Where-Object { $_.Name -match '^(dxgi|version)\.dll\.bak-' } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($bak) {
        $orig = Join-Path $GameDir ($bak.Name -replace '\.bak-.*$', '')
        Move-Item $bak.FullName $orig -Force
        Write-Host "  已恢复 $(Split-Path $orig -Leaf)（来自 $($bak.Name)）" -ForegroundColor Green
    }
    Write-Host "卸载完成。" -ForegroundColor Green
    return
}

Write-Host "== 安装 DLSS Unlocked 到：$GameDir ==" -ForegroundColor Cyan

# 1) 备份同名 DLL
$target = Join-Path $GameDir $DllName
if (Test-Path $target) {
    $bakName = "$DllName.bak-$stamp"
    Move-Item $target (Join-Path $GameDir $bakName) -Force
    Write-Host "  已备份 $DllName → $bakName" -ForegroundColor Yellow
}

# 2) 复制代理 DLL（源文件叫 dxgi.dll，必要时改名）
Copy-Item (Join-Path $src 'dxgi.dll') $target -Force
Write-Host "  复制 dxgi.dll → $DllName"

# 3) 复制配置与 NR 运行时
foreach ($f in $files) {
    $from = Join-Path $src $f
    if (Test-Path $from) { Copy-Item $from (Join-Path $GameDir $f) -Force; Write-Host "  复制 $f" }
}

# 4) 复制伴随模块目录
foreach ($d in $dirs) {
    $from = Join-Path $src $d
    if (Test-Path $from) {
        $to = Join-Path $GameDir $d
        if (Test-Path $to) { Remove-Item $to -Recurse -Force }
        Copy-Item $from $to -Recurse -Force
        Write-Host "  复制 $d\"
    }
}

# 5) 结果校验
$ok = (Test-Path $target) -and (Test-Path (Join-Path $GameDir 'OptiScaler.ini'))
Write-Host ""
if ($ok) {
    Write-Host "安装完成。" -ForegroundColor Green
    Write-Host "启动游戏后按 Insert（或 Home）呼出菜单；Upscalers 选 dlss，FrameGen 里打开 Enabled。"
    Write-Host "卸载：本脚本加 -Uninstall 参数。"
} else {
    Write-Host "安装不完整，请检查上面的输出。" -ForegroundColor Red
}
