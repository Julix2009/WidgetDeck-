#!/usr/bin/env bash
# stop.sh: stop the selected nested test session.
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=env.sh
. "$HERE/env.sh"
nested_need || exit 1
# dbus-run-session shuts down its own bus when Hyprland exits.
kill -- "$NESTED_PID"
