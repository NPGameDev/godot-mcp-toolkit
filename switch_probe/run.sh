#!/usr/bin/env bash
# Usage: run.sh <toolkit checkout> <godot binary>. Changes the checkout; use a throwaway one.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$1/addons/switch_probe"
cp "$here/plugin.gd" "$here/plugin.cfg" "$1/addons/switch_probe/"
sed -i 's#^enabled=PackedStringArray(#&"res://addons/switch_probe/plugin.cfg", #' "$1/project.godot"
code=0
timeout 120 "$2" --headless --editor --path "$1" > "$1/../switch.log" 2>&1 || code=$?
grep -E "^PROBE|Parse Error|Compile Error" "$1/../switch.log" || tail -40 "$1/../switch.log"
echo "exit $code"
grep -q "^PROBE OK" "$1/../switch.log"
