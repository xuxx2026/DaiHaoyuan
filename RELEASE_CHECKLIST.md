# 发布到 GitHub 的操作清单

## 0. 发布前合规确认

- [ ] 已确认角色美术素材（`data/img/`）的公开再分发授权；若无授权，建议改为私有仓库，或移除图片素材仅开源脚本与配置
- [ ] 保留 `LICENSE`、`THIRD_PARTY_NOTICES.md`，以及包内 `data/licence.txt`、`data/readme.txt`、`data/runtime/LICENSE`、`data/runtime/THIRD_PARTY_README`
- [ ] README 中已标注「非官方粉丝向打包」

## 1. 创建仓库并推送源码

网页端：GitHub → New repository → 名称建议 `daihaoyuan-desktop-pet` → 选 Public（或 Private）→ 勾选 Add a README 可跳过 → Create。

本地推送（在本目录执行，`xuxx2026` 换成你的 GitHub 用户名）：

```bash
git init
git add .
git commit -m "feat: 代号鸢桌宠便携版 v1.0.0"
git branch -M main
git remote add origin https://github.com/xuxx2026/daihaoyuan-desktop-pet.git
git push -u origin main
```

## 2. 上传安装包到 Releases（不要提交进 Git）

安装包约 48.1 MiB，网页直传有 50 MB 限制风险，推荐通过 Release 上传（单文件上限 2 GB）：

1. GitHub 仓库 → Releases → Draft a new release
2. Tag 填 `v1.0.0`，Title 填 `v1.0.0 - Windows x64 便携版`
3. 把原安装包复制一份并改名为 ASCII 文件名，便于 URL 稳定：
   ```bash
   cp "/c/Users/Administrator/Desktop/代号鸢桌宠-便携版-Windows-x64.zip" daihaoyuan-pet-win-x64-v1.0.0.zip
   ```
   > 仅改名，不重新压缩，SHA-256 保持不变：`c9ff76a35b052ce44d0164206de99d35c0e7ed77a67f3de5540d2a7298c7e3a8`
4. Drag and drop 上传 `daihaoyuan-pet-win-x64-v1.0.0.zip`
5. 在 Release 描述中粘贴 `docs/DOUBAO-INSTALL.md` 的「指令正文」，并把 `xuxx2026/<REPO>` 换成真实仓库地址
6. Publish release

用 GitHub CLI 的等价命令（需先 `gh auth login`）：

```bash
gh release create v1.0.0 ./daihaoyuan-pet-win-x64-v1.0.0.zip \
  --title "v1.0.0 - Windows x64 便携版" \
  --notes-file docs/DOUBAO-INSTALL.md
```

## 3. 替换占位符并二次提交

全局替换 `xuxx2026/<REPO>` 为真实 `用户名/仓库名`：

```bash
git add README.md docs/DOUBAO-INSTALL.md CHANGELOG.md
git commit -m "docs: 填入正式下载地址"
git push
```

## 4. 验证

- 浏览器打开 `https://github.com/xuxx2026/daihaoyuan-desktop-pet/releases/download/v1.0.0/daihaoyuan-pet-win-x64-v1.0.0.zip`，确认能下载且 SHA-256 一致
- 把 `docs/DOUBAO-INSTALL.md` 的指令正文发给豆包工作，验证完整安装链路
