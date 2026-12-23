<#
.SYNOPSIS
    把本地仓库推送到 GitHub，并创建 v1.0.0 Release、上传安装包。
.DESCRIPTION
    适用于已手动创建好空仓库（或已有仓库）的情况。运行时交互输入 GitHub PAT（不回显），
    不落盘、不写入 git remote 配置。
    需要的令牌权限：
      - Classic PAT：repo
      - 或 Fine-grained PAT：仅限 DaiHaoyuan 仓库，Contents = Read and write
.EXAMPLE
    .\publish.ps1
#>
param(
    [string]$Owner = "xuxx2026",
    [string]$Repo = "DaiHaoyuan",
    [string]$RepoDir = $PSScriptRoot,
    [string]$Tag = "v1.0.0",
    [string]$Title = "v1.0.0 - Windows x64 便携版",
    [string]$ZipPath = (Join-Path $PSScriptRoot "daihaoyuan-pet-win-x64-v1.0.0.zip"),
    [string]$NotesPath = (Join-Path $PSScriptRoot "docs\RELEASE_NOTES-v1.0.0.md")
)

$ErrorActionPreference = "Stop"
function Write-Step($m) { Write-Host "[*] $m" -ForegroundColor Cyan }
function Write-Ok($m)   { Write-Host "[+] $m" -ForegroundColor Green }
function Write-Fail($m) { Write-Host "[!] $m" -ForegroundColor Red; exit 1 }

if (-not (Test-Path $ZipPath)) { Write-Fail "找不到安装包：$ZipPath" }
if (-not (Test-Path $NotesPath)) { Write-Fail "找不到 Release 说明：$NotesPath" }
if (-not (Test-Path (Join-Path $RepoDir ".git"))) { Write-Fail "$RepoDir 不是 git 仓库" }

Write-Step "请输入 GitHub PAT（输入不回显，粘贴后回车）："
$secure = Read-Host -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $token = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}
if ([string]::IsNullOrWhiteSpace($token)) { Write-Fail "未输入令牌" }
$token = $token.Trim()

$apiBase = "https://api.github.com"
$headers = @{
    Authorization          = "Bearer $token"
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent"           = "DaiHaoyuan-publish"
}

Write-Step "校验令牌与仓库..."
try {
    $me = Invoke-RestMethod -Uri "$apiBase/user" -Headers $headers -Method Get
    Write-Ok "令牌用户：$($me.login)"
    $repoInfo = Invoke-RestMethod -Uri "$apiBase/repos/$Owner/$Repo" -Headers $headers -Method Get
    Write-Ok "目标仓库：$($repoInfo.full_name)（默认分支 $($repoInfo.default_branch)）"
} catch {
    Write-Fail "令牌校验失败或无权访问仓库：$($_.Exception.Message)"
}

Write-Step "推送源码到 $Owner/$Repo ..."
$env:GIT_TERMINAL_PROMPT = "0"
$pushUrl = "https://x-access-token:$token@github.com/$Owner/$Repo.git"
& git -C $RepoDir push $pushUrl "HEAD:refs/heads/$($repoInfo.default_branch)" 2>&1 | ForEach-Object { Write-Host "    $_" }
if ($LASTEXITCODE -ne 0) { Write-Fail "git push 失败（请确认令牌有 Contents 写权限）" }
Write-Ok "源码推送完成"

Write-Step "创建 Release $Tag ..."
$release = $null
try {
    $release = Invoke-RestMethod -Uri "$apiBase/repos/$Owner/$Repo/releases/tags/$Tag" -Headers $headers -Method Get
    Write-Ok "已存在 Release：$($release.html_url)"
} catch {
    $bodyJson = @{
        tag_name         = $Tag
        target_commitish = $repoInfo.default_branch
        name             = $Title
        body             = (Get-Content -Path $NotesPath -Raw -Encoding UTF8)
        draft            = $false
        prerelease       = $false
    } | ConvertTo-Json -Depth 5
    $bodyFile = Join-Path $env:TEMP ("release-body-" + [guid]::NewGuid().ToString("N") + ".json")
    [IO.File]::WriteAllText($bodyFile, $bodyJson, (New-Object System.Text.UTF8Encoding($false)))
    try {
        $release = Invoke-RestMethod -Uri "$apiBase/repos/$Owner/$Repo/releases" -Headers $headers -Method Post -ContentType "application/json; charset=utf-8" -InFile $bodyFile
        Write-Ok "Release 已创建：$($release.html_url)"
    } catch {
        Write-Fail "创建 Release 失败：$($_.Exception.Message)"
    } finally {
        Remove-Item $bodyFile -Force -ErrorAction SilentlyContinue
    }
}

$assetName = Split-Path $ZipPath -Leaf
$existing = $release.assets | Where-Object { $_.name -eq $assetName }
if ($existing) {
    Write-Ok "安装包已存在（$($existing.size) 字节），跳过上传：$($existing.browser_download_url)"
    exit 0
}

Write-Step "上传安装包 $assetName（约 48 MB，请稍候）..."
$uploadUrl = "https://uploads.github.com/repos/$Owner/$Repo/releases/$($release.id)/assets?name=$assetName"
$curl = Get-Command curl.exe -ErrorAction SilentlyContinue
if (-not $curl) { Write-Fail "系统缺少 curl.exe（Windows 10 1803 及以上自带）" }
$resp = & curl.exe -sS -X POST $uploadUrl `
    -H "Authorization: Bearer $token" `
    -H "Accept: application/vnd.github+json" `
    -H "X-GitHub-Api-Version: 2022-11-28" `
    -H "Content-Type: application/zip" `
    --data-binary "@$ZipPath"
if ($LASTEXITCODE -ne 0) { Write-Fail "上传失败：$resp" }
try {
    $asset = $resp | ConvertFrom-Json
} catch {
    Write-Fail "上传返回无法解析：$resp"
}
if (-not $asset.browser_download_url) { Write-Fail "上传失败：$resp" }
Write-Ok "上传完成：$($asset.browser_download_url)（$($asset.size) 字节）"

Write-Host ""
Write-Ok "发布完成：https://github.com/$Owner/$Repo/releases/tag/$Tag"
