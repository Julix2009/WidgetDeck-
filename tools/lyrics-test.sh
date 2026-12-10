#!/usr/bin/env bash
# Test of qml/widgets/lyrics/lyrics.sh without network: a fake curl answers from invented LRCLIB replies.
# Needs: jq.   tools/lyrics-test.sh
set -u
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
L="$HERE/../qml/widgets/lyrics/lyrics.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; fail=0
ok() { echo "ok   $1"; }; bad() { echo "FAIL $1 ($2)"; fail=1; }
check() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "got '$2', wanted '$3'"; fi; }
mkdir -p "$T/bin"
# fake curl: FAKE_MODE picks the replies; /get and /search are told apart by the URL
cat > "$T/bin/curl" <<'C'
#!/usr/bin/env bash
url=""; for a in "$@"; do case "$a" in https://*) url=$a ;; esac; done
case "$FAKE_MODE:$url" in
  down:*) exit 6 ;;
  near:*/get|plainonly:*/get|far:*/get) exit 22 ;;
  near:*/search) echo '[{"duration":170,"syncedLyrics":"[00:01.00] wrong","plainLyrics":"wrong"},{"duration":156,"syncedLyrics":"[00:01.00] near","plainLyrics":"near"}]' ;;
  far:*/search) echo '[{"duration":200,"syncedLyrics":"[00:01.00] far one","plainLyrics":""}]' ;;
  plainonly:*/search) echo '[{"duration":135,"syncedLyrics":"","plainLyrics":"only plain"}]' ;;
  upgrade:*/get) echo '{"duration":135,"syncedLyrics":"","plainLyrics":"plain from get","instrumental":false}' ;;
  upgrade:*/search) echo '[{"duration":140,"syncedLyrics":"[00:02.00] synced from search","plainLyrics":"x"}]' ;;
  exact:*/get) echo '{"duration":135,"syncedLyrics":"[00:01.00] exact","plainLyrics":"exact","instrumental":false}' ;;
  *) exit 22 ;;
esac
C
chmod +x "$T/bin/curl"
run() { FAKE_MODE=$1 PATH="$T/bin:$PATH" XDG_CACHE_HOME="$T/cache-$1" bash "$L" "Artist" "Song $1" "Album" "${2:-135}"; }
check "exact lookup" "$(run exact | jq -r '"\(.state) \(.synced)"')" "ok [00:01.00] exact"
check "length 21 s off (player reports 135, hit 156) -> the closest synchronised hit" "$(run near | jq -r .synced)" "[00:01.00] near"
check "more than 30 s off -> plain text without time stamps" "$(run far | jq -r '"\(.synced)|\(.plain)"')" "|far one"
check "only plain text found -> state ok with plain text" "$(run plainonly | jq -r '"\(.state) \(.plain)"')" "ok only plain"
check "plain text from the lookup, synchronised in the search -> synchronised" "$(run upgrade | jq -r .synced)" "[00:02.00] synced from search"
check "no network -> error" "$(run down | jq -r .state)" error
check "a network error is not cached" "$(find "$T/cache-down" -name '*.json' 2>/dev/null | wc -l)" 0
# an old "not found" from before the new matching is asked again; old found lyrics stay
d="$T/cache-near/widgetdeck/lyrics"; f=$(find "$d" -name '*.json' | head -n1)
echo '{"state":"none","synced":"","plain":"","instrumental":false}' > "$f"
check "old 'not found' entry -> asked again" "$(run near | jq -r .synced)" "[00:01.00] near"
echo '{"state":"ok","synced":"[00:09.00] kept","plain":"","instrumental":false}' > "$f"
check "old found entry -> kept" "$(run near | jq -r .synced)" "[00:09.00] kept"
check "cache file is private" "$(stat -c %a "$f")" 600
check "no temporary files left" "$(find "$d" -name '.tmp.*' | wc -l)" 0
exit "$fail"
