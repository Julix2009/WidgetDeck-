#!/usr/bin/env bash
# Test of qml/widgets/lyrics/latency.sh with an invented pw-dump: tools/audio-latency-test.sh   (needs: jq)
set -u
HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
L="$HERE/../qml/widgets/lyrics/latency.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT; fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (got '$2', wanted '$3')"; fail=1; fi; }
mkdir -p "$T/bin"
# fake pw-dump: DEFAULT = name of the default sink, or "broken"
cat > "$T/bin/pw-dump" <<'C'
#!/usr/bin/env bash
[ "$DEFAULT" = broken ] && { echo "no connection" >&2; exit 1; }
node() { printf '{"id":%s,"type":"PipeWire:Interface:Node","info":{"props":{"node.name":"%s"},"params":{"Latency":[{"direction":"Output","minQuantum":1.0,"minRate":0,"minNs":0},{"direction":"Input","minQuantum":%s,"minRate":%s,"minNs":%s}]}}}' "$@"; }
printf '['; node 1 headphones 0.0 0 252999999; printf ','; node 2 speakers 0.0 480 0; printf ','
printf '{"id":3,"type":"PipeWire:Interface:Node","info":{"props":{"node.name":"bare"},"params":{}}},'
printf '{"id":4,"type":"PipeWire:Interface:Metadata","props":{"metadata.name":"default"},"metadata":[{"key":"default.audio.sink","value":{"name":"%s"}}]}]\n' "$DEFAULT"
C
chmod +x "$T/bin/pw-dump"
run() { DEFAULT=$1 PATH="$T/bin:$PATH" bash "$L"; }
check "Bluetooth headphones: the delay in ms" "$(run headphones)" 253
check "a delay in samples counts, too" "$(run speakers)" 10
check "a sink that says nothing" "$(run bare)" 0
check "default sink is gone" "$(run nowhere)" 0
check "PipeWire does not answer" "$(run broken)" 0
[ "$fail" = 0 ] && echo "Audio latency tests passed"; exit "$fail"
