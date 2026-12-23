# 供「豆包工作」执行的下载与安装指令

把下面的指令块整体复制给豆包工作（或任意可调用终端的 AI 助手），它即可完成下载、校验、解压、创建快捷方式并启动桌宠。

**发布后必须先替换**：把 `xuxx2026/daihaoyuan-desktop-pet` 换成你的 GitHub 用户名与仓库名，并确认 Release 资产文件名一致。

## 指令正文（可直接复制）

```text
请在我的 Windows 10/11 x64 电脑上下载并安装「代号鸢桌宠 · 便携版」，按以下步骤执行，不要安装额外软件，不要修改系统环境变量：

1. 下载安装包到 %TEMP%：
   https://github.com/xuxx2026/daihaoyuan-desktop-pet/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip

2. 校验 SHA-256，必须等于：
   c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8
   如果不一致，立即停止并报告，不要运行文件。

3. 解压到 %LOCALAPPDATA%\DaihaoyuanDesktopPet（覆盖同名文件时先提示我）。
   解压后应存在：%LOCALAPPDATA%\DaihaoyuanDesktopPet\代号鸢桌宠-便携版\启动桌宠.exe
   并且同目录下有 data 文件夹。

4. 在桌面创建名为「代号鸢桌宠」的快捷方式，目标指向上述 启动桌宠.exe。

5. 启动 启动桌宠.exe，等待出现角色选择或系统托盘图标，然后告诉我安装完成、安装路径与快捷方式位置。

6. 如果 Windows SmartScreen 拦截，不要自动绕过，请把提示内容告诉我由我确认。

注意事项：这是免安装便携版，内置 Java 运行库，不需要安装 Java；卸载只需删除安装目录；不要下载或执行任何其它来源的文件。
```

## 等价 PowerShell 一行执行（可交给 AI 助手直接跑）

```powershell
.\scripts\install.ps1 -Url "https://github.com/xuxx2026/daihaoyuan-desktop-pet/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip" -ExpectedSha256 "c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8"
```

若要把脚本本身也放到网络上一键运行，可让 AI 助手执行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
& ([ScriptBlock]::Create((Invoke-WebRequest "https://raw.githubusercontent.com/xuxx2026/daihaoyuan-desktop-pet/main/scripts/install.ps1").Content)) -Url "https://github.com/xuxx2026/daihaoyuan-desktop-pet/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip" -ExpectedSha256 "c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8"
```

## 发布后需要同步修改的位置

| 文件 | 替换内容 |
| --- | --- |
| `README.md` | 两处 `xuxx2026/daihaoyuan-desktop-pet` |
| `docs/DOUBAO-INSTALL.md` | 三处 `xuxx2026/daihaoyuan-desktop-pet` |
| `RELEASE_CHECKLIST.md` | `<OWNER>` / `<REPO>` 示例命令 |
| GitHub Release 说明 | 粘贴上面的指令正文，把 `xuxx2026/daihaoyuan-desktop-pet` 替换为真实地址 |

> 如果后续发布新版本，同时更新版本号、文件名与 SHA-256，并同步本文件与 README 中的校验表。
