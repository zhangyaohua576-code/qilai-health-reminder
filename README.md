# 起来一下（iOS 原生版）

远眺 20 分钟、站起来活动肩颈 45 分钟、喝水 60 分钟。
带锁屏 Live Activity 倒计时和到时系统通知（带声音）。
暂停后继续会顺延倒计时，不会一恢复就全部响；今日完成次数按天保存。

## 怎么装到 iPhone（没有 Mac 的路线）

### 第一步：云端编译出安装包

1. 在 GitHub 新建一个空的私有仓库（例如 `qilai-health-reminder`），
   不要勾选初始化 README。
2. 把这个仓库授权给 Muse（GitHub App 安装时只选这一个仓库）。
3. Muse 把本目录推上去后，GitHub Actions 会用云端 Mac 自动编译，
   在 Actions 页面下载 `Qilai-unsigned-ipa`（未签名安装包）。

### 第二步：Windows 上装 SideStore（只需一次）

按 SideStore 官方文档的最新路线走：https://docs.sidestore.io
现在的路线是 iloader + LocalDevVPN，不要照旧教程装 AltServer / WireGuard / StosVPN。

1. iPhone 上从 App Store 装 LocalDevVPN，打开并允许添加 VPN 配置。
2. Windows 上装 iloader（从官方文档给的链接下载），数据线连 iPhone，
   手机上点「信任」。
3. iloader 里登录用来签名的 Apple ID，选中你的 iPhone，
   点 SideStore (Stable) 安装。建议单独注册一个 Apple ID 专门签名。
4. iPhone 设置 → 通用 → VPN 与设备管理，信任你的 Apple ID；
   设置 → 隐私与安全性 → 开发者模式，打开并重启（只需一次）。
5. 打开 LocalDevVPN 连接，再打开 SideStore，用同一个 Apple ID 登录。

### 第三步：装《起来一下》

1. 把 `Qilai-unsigned.ipa` 传到 iPhone（存进「文件」App）。
2. 保持 LocalDevVPN 连接，在 SideStore 的 My Apps 里点 + 选中它安装。
3. 打开 App 点开始，允许通知。锁屏就能看到倒计时。

注意：免费签名 7 天过期，每周在 SideStore 里点一次 Refresh 续期；
最多同时装 3 个免费签名的 App，SideStore 本身和锁屏小组件扩展都可能占名额。
如果安装时报数量上限，告诉 Muse，可以改一版去掉锁屏小组件、只留系统通知的。

