# 代号鸢桌宠 · 便携版（Windows x64）

基于 Shimeji-ee 的 Windows 桌面宠物便携合集，内置免安装 Java 8 运行库，解压即用。包含五套心纸君角色与当前配置，可沿屏幕边缘爬行、走动、拖拽，右键角色打开菜单，右下角系统托盘可管理或退出。

> 本项目为粉丝向整理与便携化打包，**非官方发布**，与《代号鸢》版权方无关联。发布前请阅读下方「版权与合规提示」。

## 特性

- 免安装：内置 Eclipse Temurin 8.0.514+1 JRE，无需单独安装 Java
- 一键启动：双击 `启动桌宠.exe` 即可选择角色
- 五套角色：68 / 孙策 / 左慈 / 师尊 / 袁基（对应 `data/img/` 下目录）
- 可交互：角色可沿窗口边缘爬行、被拖拽，右键角色菜单与系统托盘管理
- 便携：整个文件夹可拷贝到任意 Windows 10/11 x64 电脑

## 下载与安装

### 方式一：直接下载 Release（推荐）

1. 打开 [Releases](https://github.com/xuxx2026/DaiHaoyuan/releases/latest)，下载 `daihaoyuan-pet-win-x64-v1.0.0.zip`
2. 右键压缩包 → 全部解压缩
3. 双击解压目录中的 `启动桌宠.exe`，选择角色

> 不想下载压缩包也可以直接用仓库里的解压版，见下方方式二。

### 方式二：直接用仓库里的解压版（免解压）

仓库根目录的 [`代号鸢桌宠-便携版/`](./代号鸢桌宠-便携版/) 就是完整的解压版程序：

- 用 Git 克隆：`git clone https://github.com/xuxx2026/DaiHaoyuan.git`，然后双击 `代号鸢桌宠-便携版/启动桌宠.exe`
- 或在网页进入该目录，下载整个目录（或 `Code → Download ZIP`）后双击 `启动桌宠.exe`

### 方式三：一键脚本（PowerShell）

```powershell
.\scripts\install.ps1 -Url "https://github.com/xuxx2026/DaiHaoyuan/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip" -ExpectedSha256 "c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8"
```

脚本会下载压缩包、校验 SHA-256、解压到 `%LOCALAPPDATA%\DaihaoyuanDesktopPet`、创建桌面快捷方式并启动。

### 校验值

| 项目 | 值 |
| --- | --- |
| 文件 | `daihaoyuan-pet-win-x64-v1.0.0.zip` |
| 大小 | 50,415,813 字节（约 48.1 MiB） |
| SHA-256 | `c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8` |

校验命令：

```powershell
Get-FileHash .\daihaoyuan-pet-win-x64-v1.0.0.zip -Algorithm SHA256
```

## 使用说明

- 启动：双击 `启动桌宠.exe`
- 退出：右下角系统托盘图标 → Dismiss All / 退出
- 角色开关：托盘菜单中的 Image Set Chooser，或右键单个角色
- 分身数量：原配置开启了自动分身（Breeding=true），可在程序菜单中关闭；角色过多会占用内存
- 卸载：直接删除解压后的文件夹，无注册表残留
- 迁移：复制整个解压文件夹，或保留原压缩包到另一台电脑

## 目录结构

```text
DaiHaoyuan/
├── README.md
├── LICENSE                 # Shimeji-ee 上游 New BSD 许可
├── THIRD_PARTY_NOTICES.md  # 第三方组件与版权声明
├── CHANGELOG.md
├── docs/
│   └── DOUBAO-INSTALL.md   # 供豆包工作等 AI 助手执行的安装下载指令
├── scripts/
│   └── install.ps1         # PowerShell 一键下载/校验/解压/启动
└── 代号鸢桌宠-便携版/       # 解压版程序，可直接运行
    ├── 启动桌宠.exe
    ├── 使用说明.txt
    └── data/
        ├── Shimeji-ee.jar
        ├── conf/           # actions.xml / behaviors.xml / settings.properties
        ├── img/            # 角色图片集与各自配置
        ├── lib/            # JNA 等依赖
        ├── runtime/        # Eclipse Temurin 8 JRE 及 LICENSE
        ├── readme.txt
        └── licence.txt
```

> 压缩包约 48.1 MiB，仅存放在 Releases 附件；仓库根目录直接提供解压版，clone 或下载后即可运行。

## 常见问题

**双击 exe 没反应？** 确认已完整解压且 `启动桌宠.exe` 与 `data` 文件夹在同一目录；Windows 若提示 SmartScreen，选择「更多信息 → 仍要运行」。

**角色太多、卡顿？** 在托盘菜单中关闭自动分身或减少启用角色；参见 `data/readme.txt` 的 Trouble Shooting 章节。

**支持 macOS / Linux 吗？** 当前发布包仅适配 Windows 10/11 x64，且启动器为 Windows 可执行文件。

## 版权与合规提示

公开开源前请务必确认：

1. **角色美术素材**：包内 `data/img/` 中的心纸君角色形象来自商业游戏《代号鸢》，美术版权归原版权方所有，并不因程序本体采用 BSD 许可而自动获得公开再分发授权。若要公开作为「开源项目」，建议先获得授权，或移除第三方角色素材、仅开源打包脚本与配置。个人私下备份/使用与公开发布的法律风险不同。
2. **上游程序许可**：Shimeji-ee 采用 New BSD（BSD-3-Clause）许可，再分发时必须保留 `data/licence.txt` 中的版权声明与免责条款，已在 `LICENSE` 与 `THIRD_PARTY_NOTICES.md` 中一并保留。
3. **内置 JRE**：Eclipse Temurin 8 遵循 GPLv2 + Classpath Exception，`data/runtime/LICENSE` 与 `data/runtime/THIRD_PARTY_README` 必须随包保留。
4. **其他依赖**：JNA（LGPL）、NimROD Look And Feel（LGPLv3）、i18n 类库（MIT）的声明见 `THIRD_PARTY_NOTICES.md`。
5. 本项目不提供任何担保，详见 `LICENSE`。

## 致谢

- Shimeji 原作者 Yuki Yamada / Group Finity
- Shimeji-ee 维护者 Kilkakon 及社区贡献者（<http://kilkakon.com/shimeji>）
- Eclipse Temurin / Adoptium
- JNA、NimROD LAF 等开源组件作者
