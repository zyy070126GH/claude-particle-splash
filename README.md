# Claude Particle Splash

Claude macOS 冷启动粒子开场动画：粒子从左侧如星云般散着涌入，汇聚成 “Welcome to Claude”，随后卷成螺旋星系，收拢聚合为 Claude 橙色星芒标志，最后淡入主界面。后台切回不重播，不修改 Claude.app 本体。

## 文件

- `splash.html` — 粒子动画本体（文字凝聚、星系、标志聚合、淡入）
- `main.swift` — macOS 常驻监听器，检测 Claude 冷启动并全屏播放动画，从 Claude.app 图标提取星芒标志
- `install.sh` — 安装：复制动画到 `~/.claude-splash/`，本地编译监听器，注册 LaunchAgent `local.claudesplash`
- `uninstall.sh` — 卸载：停止服务并删除 `~/.claude-splash/` 与其 LaunchAgent
- `test.sh` — 冷启动测试脚本

## 安装

```bash
bash install.sh
```

默认针对 `/Applications/Claude.app`；如路径不同：`bash install.sh /路径/Claude.app`。装好后完全退出 Claude（Cmd+Q）再打开即可。需要 Xcode 命令行工具（`swiftc`）。

## 卸载

```bash
bash uninstall.sh
```
