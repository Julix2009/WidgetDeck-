#!/usr/bin/env bash
# One-shot JSON: uptime (s), kernel, failed systemd units (system and user). The widget runs it every 30 s while visible.
# Every external call has a timeout: a hanging call (e.g. a stuck network mount) would otherwise block the feed for good.
export LC_ALL=C
set -o pipefail
up=$(cut -d' ' -f1 /proc/uptime)
names() { awk 'NF { sub(/^[^[:alnum:]]+/, "", $1); print $1 }'; }
ok=true
sys=$(timeout 10 systemctl --failed --no-legend --plain --no-pager 2>/dev/null | names) || ok=false
usr=$(timeout 10 systemctl --user --failed --no-legend --plain --no-pager 2>/dev/null | names) || ok=false
jq -nc --argjson ok "$ok" --argjson up "${up:-0}" --arg kernel "$(uname -r)" --arg sys "$sys" --arg usr "$usr" \
    '{ok:$ok, up:$up, kernel:$kernel, sys:($sys|split("\n")|map(select(length>0))), user:($usr|split("\n")|map(select(length>0)))}'
