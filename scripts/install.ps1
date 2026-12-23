<#
.SYNOPSIS
    下载、校验、解压并启动「代号鸢桌宠 · 便携版」。
.DESCRIPTION
    面向 Windows 10/11 x64 的免安装便携版安装脚本。
    下载 Release ZIP -> 校验 SHA-256 -> 解压到 %LOCALAPPDATA%\DaihaoyuanDesktopPet
    -> 创建桌面快捷方式 -> 启动 启动桌宠.exe。
.EXAMPLE
    .\install.ps1 -Url "https://github.com/OWNER/REPO/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip" -ExpectedSha256 "c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8"
#>
param(
    [Parameter(Mandatory = $true)][string]$Url,
    [Parameter(Mandatory = $true)][string]$ExpectedSha256,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "DaihaoyuanDesktopPet"),
    [switch]$NoLaunch
)

$ErrorActionPreference = "Stop"

function Write-Step($msg) { Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "[+] $msg" -ForegroundColor Green }
function Write-Fail($msg) { Write-Host "[!] $msg" -ForegroundColor Red; exit 1 }

if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Fail "需要 PowerShell 5.0 或更高版本" }
if ($env:OS -ne "Windows_NT") { Write-Fail "仅支持 Windows 系统" }

$zipPath = Join-Path $env:TEMP "daihaoyuan-pet-win-x64-v1.0.0.zip"

Write-Step "下载安装包..."
try {
    Invoke-WebRequest -Uri $Url -OutFile $zipPath -UseBasicParsing
} catch {
    Write-Fail "下载失败：$($_.Exception.Message)"
}
Write-Ok "已下载到 $zipPath"

Write-Step "校验 SHA-256..."
$actual = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
$expect = $ExpectedSha256.Replace(" ", "").ToLowerInvariant()
Write-Host "    期望: $expect"
Write-Host "    实际: $actual"
if ($actual -ne $expect) { Remove-Item $zipPath -Force -ErrorAction SilentlyContinue; Write-Fail "校验不通过，已删除下载文件，未执行任何安装" }
Write-Ok "校验通过"

Write-Step "解压到 $InstallDir ..."
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
$tempExtract = Join-Path $env:TEMP ("daihaoyuan-pet-extract-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempExtract -Force | Out-Null
try {
    Expand-Archive -Path $zipPath -DestinationPath $tempExtract -Force
    $inner = Get-ChildItem -Path $tempExtract -Directory | Select-Object -First 1
    $exe = Join-Path $inner.FullName "启动桌宠.exe"
    $dataDir = Join-Path $inner.FullName "data"
    if (-not (Test-Path $exe) -or -not (Test-Path $dataDir)) { throw "压缩包结构不符合预期，缺少 启动桌宠.exe 或 data 目录" }
    Copy-Item -Path (Join-Path $inner.FullName "*") -Destination $InstallDir -Recurse -Force
} catch {
    Write-Fail "解压失败：$($_.Exception.Message)"
} finally {
    Remove-Item $tempExtract -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Ok "解压完成"

$launcher = Join-Path $InstallDir "启动桌宠.exe"
if (-not (Test-Path $launcher)) { Write-Fail "未找到启动程序：$launcher" }

Write-Step "创建桌面快捷方式..."
try {
    $desktop = [Environment]::GetFolderPath("Desktop")
    $shortcutPath = Join-Path $desktop "代号鸢桌宠.lnk"
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $launcher
    $shortcut.WorkingDirectory = $InstallDir
    $shortcut.Description = "启动代号鸢桌宠（便携版）"
    $shortcut.Save()
    Write-Ok "快捷方式：$shortcutPath"
} catch {
    Write-Host "[!] 快捷方式创建失败（不影响使用）：$($_.Exception.Message)" -ForegroundColor Yellow
}

if (-not $NoLaunch) {
    Write-Step "启动桌宠..."
    Start-Process -FilePath $launcher -WorkingDirectory $InstallDir
    Write-Ok "已启动，右下角系统托盘可管理或退出"
}

Write-Host ""
Write-Ok "安装完成。卸载时直接删除目录：$InstallDir"
