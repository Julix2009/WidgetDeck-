#!/usr/bin/env bash
# latency.sh: how long the sound takes from the player to your ear, in milliseconds, as PipeWire reports it for the default output
# (Bluetooth headphones: 150 to 300, a sound card: next to nothing). The player does not know about it, so the lyrics would run ahead of the
# singer by that much. Prints 0 when it is not known (no PipeWire, no pw-dump).
export LC_ALL=C
ms=$(pw-dump 2>/dev/null | jq -r '
    ([.[] | select(.type == "PipeWire:Interface:Metadata") | .metadata[]? | select(.key == "default.audio.sink") | .value.name] | .[0]) as $sink
    | [.[] | select(.type == "PipeWire:Interface:Node" and $sink != null and .info.props["node.name"] == $sink)
       | .info.params.Latency[]? | select(.direction == "Input") | (.minNs // 0) / 1e6 + (.minRate // 0) / 48]
    | (max // 0) | round' 2>/dev/null)
case "$ms" in ''|*[!0-9]*) ms=0 ;; esac
[ "$ms" -gt 2000 ] && ms=0                          # nonsense from a driver
echo "$ms"
