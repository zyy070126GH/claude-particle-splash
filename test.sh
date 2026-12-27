#!/bin/bash
# 在“终端”里运行（会退出 Claude）；终端需要“屏幕录制”权限
L="$HOME/Library/Logs/ClaudeSplash.log"; OUT="$(cd "$(dirname "$0")" && pwd)/shots"; mkdir -p "$OUT"; touch "$L"
n(){ wc -l < "$L" | tr -d ' '; }
osascript -e 'quit app "Claude"'; sleep 3
a=$(n); open -a Claude
for i in $(seq -w 1 30); do screencapture -x -m "$OUT/$i.png"; sleep 0.25; done
sleep 4; b=$(n)
open -a Finder; sleep 2; open -a Claude; sleep 3; c=$(n)
echo "冷启动播放次数: $((b-a))（应为 1）"
echo "切回后新增次数: $((c-b))（应为 0）"
echo "截图在 $OUT"
