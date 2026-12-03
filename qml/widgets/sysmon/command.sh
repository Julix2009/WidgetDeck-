#!/usr/bin/env bash
# The "own command" widget: runs the command the user typed in the widget's settings (sh -c, at most 30 s) and prints
# "<exit code>\n<output>" (stdout and stderr, colour codes removed, at most 16 KB).
cmd="${1:-}"
[ -n "$cmd" ] || { printf '0\n'; exit 0; }
out="$(timeout 30 sh -c "$cmd" 2>&1 </dev/null)"; rc=$?
printf '%s\n' "$rc"
printf '%s' "$out" | LC_ALL=C sed 's/\x1b\[[0-9;?]*[ -/]*[@-~]//g' | head -c 16000
