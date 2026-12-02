#!/bin/sh
# Test lua/zellij-title.lua without a zellij session.
# Puts a fake `zellij` that logs its arguments first on PATH, plays a 1-second
# generated tone with a known title, and checks the rename call.
set -eu

root=$(cd "$(dirname "$0")/../../../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir "$tmp/bin"
cat > "$tmp/bin/zellij" <<FAKE
#!/bin/sh
printf '%s|' "\$@" >> "$tmp/zellij.log"
echo >> "$tmp/zellij.log"
FAKE
chmod +x "$tmp/bin/zellij"

PATH="$tmp/bin:$PATH" ZELLIJ_PANE_ID=42 mpv --no-config --no-video --ao=null \
    --length=1 --script="$root/lua/zellij-title.lua" \
    --force-media-title="Test Title" av://lavfi:sine >/dev/null 2>&1

expected='action|rename-pane|--pane-id|42|Test Title|'
actual=$(cat "$tmp/zellij.log" 2>/dev/null || true)
if [ "$actual" = "$expected" ]; then
    echo "PASS: $actual"
else
    echo "FAIL: expected '$expected', got '$actual'" >&2
    exit 1
fi
