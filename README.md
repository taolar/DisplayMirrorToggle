# 🖥️ DisplayMirrorToggle（Mac 屏幕镜像开关）

<p align="center">
  <img src="https://img.shields.io/badge/macOS-CoreGraphics%20%2B%20Swift-000000?style=flat-square&logo=apple" alt="macOS Swift" />
  <img src="https://img.shields.io/badge/Multi--Monitor-Extend%20%E2%86%94%20Mirror-10B981?style=flat-square" alt="Extend Mirror Toggle" />
  <img src="https://img.shields.io/badge/Version-v1.0.0-10B981?style=flat-square" alt="Version" />
  <img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT License" />
</p>

> **One-click macOS dual-display Extend ↔ Mirror toggle utility** — automatically snapshots your exact dual-monitor arrangement, primary screen, and resolution before mirroring, and faithfully restores it when switching back to extended mode.
>
> **DisplayMirrorToggle（Mac 屏幕镜像开关）** 是一款超轻量原生 macOS 小工具：双击即可在「扩展桌面」与「屏幕镜像」之间一键切换，切回扩展桌面时自动精准还原原先的左右/上下摆放位置、主副屏与分辨率。

---

## ✨ Highlights / 核心亮点

- **Auto-Snapshot & Exact Restore**：切入镜像模式前自动保存当前扩展布局至 `~/Library/Application Support/DisplayMirrorToggle/extended-profile.json`，切回时按在线显示器 ID 精准复原，告别每次取消镜像后重新拖屏幕排列的烦恼。
- **Native CoreGraphics + `displayplacer`**：原生 Swift 调用 `CGGetOnlineDisplayList` 实时识别在线显示器与镜像状态，轻量零常驻后台内存占用。
- **Double-Click App & Notification Feedback**：内置 AppleScript 封装为可双击 `.app`（可拖入程序坞或配合 Spotlight / Raycast 一键触发），每次切换自动弹出系统通知反馈结果。

## 🏗️ Toggle Flow / 切换逻辑

```mermaid
flowchart LR
    RUN["Click 屏幕镜像开关.app"] --> CHECK{"Currently\nMirrored?"}
    CHECK -->|"No (Extended)"| SAVE["Snapshot Layout\n(extended-profile.json)"]
    SAVE --> MIRROR["Switch to Mirror Mode\nvia displayplacer"]
    CHECK -->|"Yes (Mirrored)"| RESTORE["Load Saved Profile\n& Restore Exact Layout"]
    MIRROR --> NOTIFY["macOS Notification"]
    RESTORE --> NOTIFY
```

## 🚀 Quick Start / 构建与使用

### Prerequisites / 环境依赖
- macOS
- [`displayplacer`](https://github.com/jakehilborn/displayplacer)：
  ```bash
  brew install displayplacer
  ```

### Build / 一键构建 `.app`
```bash
git clone https://github.com/taolar/DisplayMirrorToggle.git
cd DisplayMirrorToggle
chmod +x scripts/build.sh
./scripts/build.sh
# 生成可双击应用：dist/屏幕镜像开关.app
```

---

<p align="center">
  如果这个小工具让你切换双屏镜像不再折腾系统设置，欢迎点一颗 ⭐ <b>Star</b>！<br/>
  If DisplayMirrorToggle saves you clicks every time you present or mirror screens, please drop a ⭐ <b>Star</b>!
</p>
