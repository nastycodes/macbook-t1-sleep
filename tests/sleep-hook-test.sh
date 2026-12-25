#!/bin/sh
# The sleep hook against a made-up /sys, with a modprobe that only notes.
set -eu
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
mkdir -p "$w/run" "$w/sys/class/dmi/id" "$w/sys/bus/pci/drivers/brcmfmac/0000:02:00.0"
printf '#!/bin/sh\necho "$@" >> "%s/log"\nexit ${FAIL:-0}\n' "$w" > "$w/modprobe"; chmod +x "$w/modprobe"
hook() { : > "$w/log"; T1_TEST_ROOT=$w T1_TEST_MODPROBE=$w/modprobe sh debian/sleep-hook "$@" suspend 2>/dev/null; }
is() { [ "$(cat "$w/log")" = "$2" ] || { echo "FAILED: $1"; exit 1; }; }
model() { echo "$1" > "$w/sys/class/dmi/id/product_name"; }
wifi() { echo "$1" > "$w/sys/bus/pci/drivers/brcmfmac/0000:02:00.0/device"; }
model MacBookPro14,2; wifi 0x43ba
hook pre;  is "unloads before sleep" "-r brcmfmac_wcc brcmfmac"
hook post; is "loads after sleep" "brcmfmac"
hook post; is "loads only once" ""
FAIL=1; export FAIL; hook pre; hook post; is "loads even if unloading failed" "brcmfmac"; unset FAIL
wifi 0x4464; hook pre; is "leaves another chip" ""; hook post; is "and doesn't load for it" ""
model MacBookPro14,3; wifi 0x43ba; hook pre; is "leaves another model" ""
echo "sleep hook: passed"
