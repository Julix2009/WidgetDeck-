#!/usr/bin/env bash
# lyrics.sh <artist> <title> <album> <seconds> : prints ONE json line {"state": "ok" | "none" | "error", "synced": "<LRC>", "plain": "<text>", "instrumental": false}.
# Source: LRCLIB (https://lrclib.net, free, no key). Sent: artist, title, album, length and - like with every connection - your IP address.
# Found lyrics are cached in ~/.cache/widgetdeck/lyrics/ (private files): synchronised 30 days, only plain text 7 days (a synchronised version may
# appear later), "not found" one day; a network error is never cached. Cache files older than 40 days are removed.
# Matching: the exact lookup first; else the search hit with synchronised lyrics whose length is closest to the song (at most 30 s off: players
# often report a slightly different length); else the closest hit as plain text without time stamps.
export LC_ALL=C
artist="${1:-}"; title="${2:-}"; album="${3:-}"; secs="${4:-0}"
[ -n "$title" ] || { echo '{"v":2,"state":"none","synced":"","plain":"","instrumental":false}'; exit 0; }
case "$secs" in ''|*[!0-9]*) secs=0 ;; esac

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/widgetdeck/lyrics"
key=$(printf '%s\n%s\n%s\n%s' "$artist" "$title" "$album" "$secs" | sha1sum | cut -d' ' -f1)
cache="$cache_dir/$key.json"
if [ -f "$cache" ]; then
    state=$(jq -r '.state // ""' "$cache" 2>/dev/null)
    age=$(( $(date +%s) - $(stat -c %Y "$cache" 2>/dev/null || echo 0) ))
    kind=$(jq -r '(if .state == "none" then "none" elif (.synced // "") == "" and (.instrumental // false | not) then "plain" else "ok" end) as $k
                  | if $k != "ok" and .v != 2 then "old" else $k end' "$cache" 2>/dev/null)
    # old = "not found" / plain text from before the 30 s matching: ask again (found synchronised lyrics stay)
    case "$kind" in none) limit=86400 ;; plain) limit=604800 ;; ok) limit=2592000 ;; *) limit=0 ;; esac
    if [ -n "$state" ] && [ "$age" -lt "$limit" ]; then cat "$cache"; exit 0; fi
fi

api="https://lrclib.net/api"
ua="WidgetDeck (https://github.com/Julix2009/WidgetDeck-)"
get() { curl -sS -m 15 --fail -A "$ua" -G "$@" 2>/dev/null; }

# the best search hit (see above) as one json object, nothing when there is none; exit 1 = no network
search() {
    local res
    res=$(get "$api/search" --data-urlencode "track_name=$title" ${artist:+--data-urlencode "artist_name=$artist"}) || return 1
    printf '%s' "$res" | jq -c --argjson d "$secs" '
        def off: if $d == 0 then 0 else (((.duration // 0) - $d) | fabs) end;
        (if type == "array" then [.[] | select(type == "object")] else [] end) as $all
        | ([$all[] | select((.syncedLyrics // "") != "") | {h: ., x: off}] | sort_by(.x) | map(select(.x <= 30)) | .[0].h) as $s
        | if $s then $s
          else ([$all[] | select((.plainLyrics // "") != "" or (.syncedLyrics // "") != "") | {h: ., x: off}] | sort_by(.x) | .[0].h) as $p
          | if $p then $p | .plainLyrics = (if (.plainLyrics // "") != "" then .plainLyrics else (.syncedLyrics | gsub("\\[[0-9:.]+\\] ?"; "")) end) | .syncedLyrics = ""
            else empty end
          end' 2>/dev/null
    return 0
}

reply=""; net=ok
args=(--data-urlencode "track_name=$title")
[ -n "$artist" ] && args+=(--data-urlencode "artist_name=$artist")
[ -n "$album" ] && args+=(--data-urlencode "album_name=$album")
[ "$secs" -gt 0 ] && args+=(--data-urlencode "duration=$secs")
reply=$(get "$api/get" "${args[@]}"); rc=$?
if [ "$rc" -eq 0 ]; then
    # only plain text (and not an instrumental): a search hit may have it synchronised
    if [ "$(printf '%s' "$reply" | jq -r '(.syncedLyrics // "") == "" and (.instrumental // false | not)' 2>/dev/null)" = "true" ]; then
        better=$(search) && [ "$(printf '%s' "$better" | jq -r '(.syncedLyrics // "") != ""' 2>/dev/null)" = "true" ] && reply=$better
    fi
elif [ "$rc" -eq 22 ]; then
    reply=$(search) || net=down                     # 22 = HTTP error (404 = not found): search
else
    net=down
fi
if [ "$net" = "down" ]; then echo '{"v":2,"state":"error","synced":"","plain":"","instrumental":false}'; exit 0; fi

out=$(printf '%s' "${reply:-null}" | jq -c 'if . == null or (type != "object") then {v:2,state:"none",synced:"",plain:"",instrumental:false}
    else {v: 2, state: (if ((.syncedLyrics // "") != "" or (.plainLyrics // "") != "" or (.instrumental // false)) then "ok" else "none" end),
          synced: (.syncedLyrics // ""), plain: (.plainLyrics // ""), instrumental: (.instrumental // false)} end' 2>/dev/null) \
    || out='{"v":2,"state":"none","synced":"","plain":"","instrumental":false}'
umask 077
if mkdir -p "$cache_dir" 2>/dev/null; then
    tmp=$(mktemp "$cache_dir/.tmp.XXXXXX") && printf '%s\n' "$out" > "$tmp" && mv -f "$tmp" "$cache"
    find "$cache_dir" -maxdepth 1 -name '*.json' -mtime +40 -delete 2>/dev/null
fi
printf '%s\n' "$out"
