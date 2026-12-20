#!/usr/bin/env bash
# End-to-end test of the Untis client against the local mock server (invented data, test key, self-signed cert, HTTPS + verification ON).
# Needs: python3, openssl, jq.   tools/untis-test.sh
set -u
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CLIENT="$HERE/../qml/widgets/timetable/untis.py"; MOCK="$HERE/untis-mock.py"
T="$(mktemp -d)"; PORT=$((20000 + RANDOM % 20000)); fail=0; MPID=""
cleanup() { [ -n "$MPID" ] && kill "$MPID" 2>/dev/null; rm -rf "$T"; }; trap cleanup EXIT
ok() { echo "ok   $1"; }; bad() { echo "FAIL $1 ($2)"; fail=1; }
check() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "got '$2', wanted '$3'"; fi; }
printf '{"server":"localhost:%s","school":"testschule","user":"test.user","key":"GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"}\n' "$PORT" > "$T/secret.json"; chmod 600 "$T/secret.json"

# Untis uses its own urllib opener to retain certificate and redirect settings.
WIDGETDECK_UNTIS_FILE="$T/secret.json" XDG_CACHE_HOME="$T/transport-cache" python3 -I -B - "$CLIENT" <<'PY' || fail=1
import http.client
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import urllib.request
from contextlib import redirect_stdout
from unittest.mock import patch

client = sys.argv[1]
cached = {"fetched": 0, "grid": {"MON": []}, "lessons": [{"subject": "Cached lesson"}]}
failed = False
for error in (http.client.IncompleteRead(b"partial", 10), http.client.RemoteDisconnected()):
    cache_home = Path(os.environ["XDG_CACHE_HOME"]) / type(error).__name__
    cache = cache_home / "widgetdeck" / "timetable.json"
    cache.parent.mkdir(parents=True)
    cache.write_text(json.dumps(cached), encoding="utf-8")
    output = io.StringIO()
    with patch.object(urllib.request.OpenerDirector, "open", side_effect=error) as request, \
            patch.dict(os.environ, XDG_CACHE_HOME=str(cache_home)), \
            patch.object(sys, "argv", [client, "fetch"]), redirect_stdout(output):
        runpy.run_path(client, run_name="__main__")
    result = json.loads(output.getvalue())
    name = type(error).__name__ + ": returns the cached timetable as stale"
    if request.call_count == 1 and result == dict(cached, state="stale", source="untis"):
        print("ok  ", name)
    else:
        print("FAIL", name, result)
        failed = True
for error in (http.client.IncompleteRead(b"partial", 10), http.client.BadStatusLine("invalid status")):
    output = io.StringIO()
    with patch.object(urllib.request.OpenerDirector, "open", side_effect=error) as request, \
            patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], 1)), \
            patch.object(sys, "argv", [client, "doctor"]), redirect_stdout(output):
        runpy.run_path(client, run_name="__main__")
    lines = output.getvalue().splitlines()
    name = type(error).__name__ + ": doctor reports the HEAD probe failed and still prints cache status"
    if request.call_count == 1 and request.call_args.args[0].get_method() == "HEAD" \
            and lines[-2:] == ["server: not reachable", "last fetch: never"]:
        print("ok  ", name)
    else:
        print("FAIL", name, lines)
        failed = True
sys.exit(failed)
PY
if [ "${1:-}" = --transport-only ]; then exit "$fail"; fi

openssl req -x509 -newkey rsa:2048 -nodes -keyout "$T/key.pem" -out "$T/cert.pem" -days 2 -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" 2>/dev/null
export WIDGETDECK_UNTIS_FILE="$T/secret.json" WIDGETDECK_UNTIS_CAFILE="$T/cert.pem" XDG_CACHE_HOME="$T/cache" UNTIS_MOCK_LOGINS="$T/logins"
# the client takes data that is only a few seconds old from the cache: make it old, so the next fetch asks the server
age() { local f="$T/cache/widgetdeck/timetable.json"; [ -f "$f" ] || return 0; jq -c '.fetched = 0' "$f" > "$T/aged" && cat "$T/aged" > "$f"; }
start() { age; [ -n "$MPID" ] && kill "$MPID" 2>/dev/null; wait "$MPID" 2>/dev/null; python3 "$MOCK" "$PORT" "$T/cert.pem" "$T/key.pem" "$1" >"$T/mock.log" 2>&1 & MPID=$!; sleep 1; }
st() { python3 -I "$CLIENT" fetch | jq -r .state; }
python3 -I -B -c "
import importlib.util
sp=importlib.util.spec_from_file_location('u','$CLIENT'); u=importlib.util.module_from_spec(sp); sp.loader.exec_module(u)
assert u.totp('GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ', 59)=='287082'" && ok "TOTP matches the RFC 6238 vector" || bad "TOTP" "vector"
check "no secret -> unconfigured" "$(WIDGETDECK_UNTIS_FILE=$T/nonexistent python3 -I "$CLIENT" fetch | jq -r .state)" unconfigured
start ok;       check "login + timetable" "$(st)" ok
n="$(python3 -I "$CLIENT" fetch | jq '.lessons|length')"; check "lessons returned" "$n" 6
note="$(python3 -I "$CLIENT" fetch | jq -r '[.lessons[].note]|join(" ")')"
case "$note" in *@*|*123456789*) bad "sanitising" "$note" ;; *) ok "e-mail address and long number removed from notes" ;; esac
check "cache file is private" "$(stat -c %a "$T/cache/widgetdeck/timetable.json")" 600
check "verify ok" "$(python3 -I "$CLIENT" verify)" ok
start revoked;  check "revoked key -> expired, cache kept" "$(python3 -I "$CLIENT" fetch | jq -r '"\(.state) \(.lessons|length)"')" "expired 6"
check "verify auth" "$(python3 -I "$CLIENT" verify)" auth
start ok;       check "after a refused login no new attempt for a while" "$(st)" expired
rm -f "$T/cache/widgetdeck/timetable-auth.json"; check "hold removed (what the setup does) -> logs in again" "$(st)" ok
age; : > "$T/logins"
pids=""; for i in 1 2 3; do python3 -I "$CLIENT" fetch | jq -r .state > "$T/par.$i" & pids="$pids $!"; done
# shellcheck disable=SC2086  # word splitting of the pid list is wanted
wait $pids
check "three fetches at once -> all ok" "$(cat "$T"/par.* | sort -u | tr -d '\n')" ok
check "three fetches at once -> one login (the others wait and take its result)" "$(wc -l < "$T/logins")" 1
check "a fetch right after that -> ok" "$(st)" ok
check "a fetch right after that -> still one login (the same one-time code is not sent again)" "$(wc -l < "$T/logins")" 1
check "no temporary cache files left" "$(find "$T/cache/widgetdeck" -name '*.tmp' | wc -l)" 0
python3 -I -B -c "
import importlib.util
sp=importlib.util.spec_from_file_location('u','$CLIENT'); u=importlib.util.module_from_spec(sp); sp.loader.exec_module(u)
op=u.Session({'server':'localhost','school':'s'}).op
assert any(isinstance(h,u.NoRedirect) for h in op.handlers) and u.NoRedirect().redirect_request(None,None,302,'',{},'http://x') is None" && ok "redirects are not followed" || bad "redirects" "followed"
start broken;   check "server error -> stale with cache" "$(python3 -I "$CLIENT" fetch | jq -r '"\(.state) \(.lessons|length)"')" "stale 6"
kill "$MPID"; wait "$MPID" 2>/dev/null; MPID=""
check "server down -> stale with cache" "$(st)" stale
rm -rf "$T/cache"; check "server down, no cache -> offline" "$(st)" offline
start quirks;   check "ISO times, empty labels, unpublished next week (-7004) -> ok" "$(python3 -I "$CLIENT" fetch | jq -r '"\(.state) \(.grid.MON[0].start) \(.grid.MON[0].label) \(.lessons|length)"')" "ok 08:00 1 3"
start ok;       check "untrusted certificate is refused" "$(WIDGETDECK_UNTIS_CAFILE='' python3 -I "$CLIENT" verify)" net
if grep -rq GEZDGNBVGY3TQOJQ "$T/cache" "$T/mock.log" 2>/dev/null; then bad "secrecy" "key found in cache or log"; else ok "key is not in the cache or the server log"; fi
out="$(python3 -I "$CLIENT" fetch; python3 -I "$CLIENT" verify; python3 -I "$CLIENT" doctor 2>&1)"
case "$out" in *GEZDGNBVGY3TQOJQ*|*test.user*|*testschule*|*localhost*) bad "output" "secret value printed" ;; *) ok "no key, user, school or server name in any output" ;; esac
exit "$fail"
