#!/usr/bin/env bash
# Update recovery and shell lifecycle using stubs in temporary clones: bash tools/update-test.sh
# shellcheck disable=SC2034 # rc is read by the eval in check()
set -u
REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fails=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; cat "$T"/*/out | tail -n 8; fails=$((fails + 1)); fi; }
g() { git -c user.name=t -c user.email=t@example.invalid -c init.defaultBranch=main "$@"; }

# run_case <name> <old install.sh body> <installed rev known: yes|no> [checkout|rollback|success]
run_case() {
    local d="$T/$1" old="$2" known="$3" mode="${4:-}" rev new='exit 1'
    local -a options=(--no-restart)
    mkdir -p "$d/src/lib" "$d/user/.cache/widgetdeck" "$d/user/.local/bin"
    cp "$REPO/update.sh" "$d/src/"; cp "$REPO"/lib/*.sh "$d/src/lib/"
    printf '#!/bin/sh\necho install >> "$TRACE"\n%s\n' "$old" > "$d/src/install.sh"; chmod +x "$d/src/install.sh"; echo 1.0.0 > "$d/src/VERSION"
    g -C "$d/src" init -q; g -C "$d/src" add -A; g -C "$d/src" commit -qm old
    g clone -q "$d/src" "$d/clone"; rev="$(git -C "$d/clone" rev-parse HEAD)"
    [ "$mode" = success ] && new='exit 0'
    printf '#!/bin/sh\necho install >> "$TRACE"\n%s\n' "$new" > "$d/src/install.sh"
    echo 2.0.0 > "$d/src/VERSION"; echo tracked > "$d/src/new-file"
    g -C "$d/src" add -A; g -C "$d/src" commit -qm new
    [ "$known" = yes ] && printf 'INSTALLED_REV=%s\n' "$rev" > "$d/user/.cache/widgetdeck/install-state"
    if [ -n "$mode" ]; then
        options=()
        printf '#!/bin/sh\nprintf "%%s\\n" "$1" >> "$TRACE"\n' > "$d/user/.local/bin/widgetdeck"
        chmod +x "$d/user/.local/bin/widgetdeck"
    fi
    case "$mode" in
        checkout) echo untracked > "$d/clone/new-file" ;;
        rollback)
            g -C "$d/clone" pull -q --ff-only || return
            printf 'INSTALLED_REV=%s\nPREV_REV=%s\n' "$(git -C "$d/clone" rev-parse HEAD)" "$rev" > "$d/user/.cache/widgetdeck/install-state"
            options=(--rollback)
            ;;
    esac
    LC_ALL=C TRACE="$d/trace" HOME="$d/user" WIDGETDECK_LANG=en bash "$d/clone/update.sh" --yes --no-packages "${options[@]}" --prefix "$d/user" > "$d/out" 2>&1
}
said() { grep -q -- "$2" "$T/$1/out"; }
kept() { grep -q '^PREV_REV=.' "$T/$1/user/.cache/widgetdeck/install-state"; }

run_case restored 'exit 0' yes
check "old version restored: says so" 'said restored "old version is back in place"'
run_case broken 'exit 1' yes
check "restore fails: does not claim it" '! said broken "is back in place" && said broken "could NOT be restored"'
check "restore fails: --rollback stays possible" 'kept broken'
run_case unknown 'exit 0' no
check "installed version unknown: says nothing was rolled back" '! said unknown "is back in place" && said unknown "nothing was rolled back"'

run_case checkout 'exit 0' yes checkout
rc=$?
check "checkout failed on the untracked file before install" '[ "$rc" -ne 0 ] && said checkout "untracked working tree files would be overwritten"'
check "checkout failure restarts the stopped shell exactly once" '[ "$(cat "$T/checkout/trace")" = "$(printf "status\nstop\nrestart")" ]'

run_case rollback 'exit 1' yes rollback
rc=$?
check "rollback installer failed" '[ "$rc" -ne 0 ] && said rollback "Installing the old version failed"'
check "rollback install failure restarts the stopped shell exactly once" '[ "$(cat "$T/rollback/trace")" = "$(printf "status\nstop\ninstall\nrestart")" ]'

run_case success 'exit 1' yes success
rc=$?
check "successful update restarts the stopped shell exactly once" '[ "$rc" -eq 0 ] && [ "$(cat "$T/success/trace")" = "$(printf "status\nstop\ninstall\nrestart")" ]'

[ "$fails" = 0 ] && echo "all update tests passed" || echo "$fails failed"
[ "$fails" = 0 ]
