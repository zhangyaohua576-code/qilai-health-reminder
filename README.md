# 起来一下（iOS 原生版）

远眺 20 分钟、站起来活动肩颈 45 分钟、喝水 60 分钟。
带锁屏 Live Activity 倒计时和到时系统通知（带声音）。

## 怎么装到 iPhone（没有 Mac 的路线）

1. 把本目录推到一个 GitHub 仓库，GitHub Actions 会用云端 Mac 自动编译，
   在 Actions 页面下载 `Qilai-unsigned-ipa`（未签名安装包）。
2. Windows 电脑上按 SideStore 官方指南做一次设置：https://sidestore.io
   （用你的 Apple ID 免费签名；建议单独注册一个 Apple ID 专门签名。）
3. 把 `Qilai-unsigned.ipa` 传到 iPhone，在 SideStore 里点 + 选择它安装。
4. iPhone 设置 → 隐私与安全性 → 开发者模式，打开并重启（只需一次）。
5. 打开 App 点开始，允许通知。锁屏就能看到倒计时。

注意：免费签名 7 天过期，每周在 SideStore 里点一次 Refresh 续期；
最多同时装 3 个免费签名的 App。
