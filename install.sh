#!/bin/bash
set -e
APP="${1:-/Applications/Claude.app}"
[ -d "$APP" ] || { echo "找不到 $APP，用法: bash install.sh /路径/Claude.app"; exit 1; }
cd "$(dirname "$0")"
D="$HOME/.claude-splash"; P="$HOME/Library/LaunchAgents/local.claudesplash.plist"
mkdir -p "$D" "$HOME/Library/LaunchAgents"
cp splash.html "$D/"
swiftc -O main.swift -o "$D/ClaudeSplash"
cat > "$P" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>Label</key><string>local.claudesplash</string>
<key>ProgramArguments</key><array><string>$D/ClaudeSplash</string><string>$APP</string></array>
<key>RunAtLoad</key><true/><key>KeepAlive</key><true/>
<key>LimitLoadToSessionType</key><string>Aqua</string>
</dict></plist>
PL
launchctl bootout "gui/$(id -u)/local.claudesplash" 2>/dev/null && sleep 1 || true
launchctl bootstrap "gui/$(id -u)" "$P"
echo "装好了。完全退出 Claude (Cmd+Q) 再打开即可。"
