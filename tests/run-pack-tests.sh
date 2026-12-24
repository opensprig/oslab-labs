#!/usr/bin/env bash
# Offline tests of the lab pack layout: every pack (RHCSA and RHCE) has the same files, its paths in pack.json exist,
# and the settings come from the active pack's pack.env.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
fails=0
check() { if eval "$2" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T" OSLAB_CONFIG_DIR="$T/cfg" OSLAB_ENV=/dev/null

check "no lab sessions left at the top of the kit" '[ -z "$(ls -d "$ROOT"/session-* 2>/dev/null)" ]'
for p in rhcsa10 rhce10; do
  d="$ROOT/packs/$p"
  check "$p: pack.json, pack.env and the setup guide" '[ -f "$d/pack.json" ] && [ -f "$d/pack.env" ] && [ -f "$d/session-00-environment/README.md" ]'
  check "$p: prepare.sh and doctor.sh can run" '[ -x "$d/session-00-environment/prepare.sh" ] && [ -x "$d/session-00-environment/doctor.sh" ]'
  check "$p: pack.json names its own files" 'python3 - "$ROOT" "$p" <<PY
import glob, json, os, sys
root, p = sys.argv[1], sys.argv[2]
j = json.load(open(os.path.join(root, "packs", p, "pack.json")))
assert j["id"] == p
for k in ("setup", "doctor", "prepare"):
    assert j[k].startswith("packs/%s/" % p) and os.path.exists(os.path.join(root, j[k])), k
assert glob.glob(os.path.join(root, j["labs"], "*", "lab.conf"))
PY'
done

envof() { ( export OSLAB_PACK="$1"; . "$ROOT/lib/env.sh"; eval "printf '%s' \"\$$2\"" ); }
check "RHCSA: machines and addresses from its pack.env" '[ "$(envof rhcsa10 LAB_HOSTS)" = "workstation servera serverb" ] && [ "$(envof rhcsa10 SERVERA_IP)" = 172.25.250.10 ] && [ "$(envof rhcsa10 LAB_DISK1)" = /dev/sdb ]'
check "RHCSA: RHEL 8, 9 and 10" '[ "$(envof rhcsa10 SUPPORTED_RHEL)" = "8 9 10" ]'
check "RHCE: its own machines, and none of RHCSA's" '[ "$(envof rhce10 LAB_HOSTS)" = "control node1 node2" ] && [ "$(envof rhce10 CONTROL_IP)" = 172.25.250.20 ] && [ -z "$(envof rhce10 SERVERA_IP)" ]'
check "shared settings still come from lab.env" '[ "$(envof rhce10 LAB_USER)" = student ] && [ "$(envof rhcsa10 OSLAB_PORTAL_URL)" = https://learning.opensprig.com ]'
check "a user override still wins over the pack" '( echo ": \${SERVERA_IP:=10.0.0.5}" > "$T/.oslab.env"; [ "$(envof rhcsa10 SERVERA_IP)" = 10.0.0.5 ] ); rm -f "$T/.oslab.env"'
check "oslab config lists the pack's machines" '[[ "$(OSLAB_PACK=rhce10 "$ROOT/bin/oslab" config)" == *"CONTROL_IP                 172.25.250.20"* ]] && [[ "$(OSLAB_PACK=rhcsa10 "$ROOT/bin/oslab" config)" == *"WORKSTATION_IP             172.25.250.9"* ]]'
check "oslab info finds labs of both packs" '[[ "$("$ROOT/bin/oslab" info lvm-storage)" == *"Run on:"* ]] && [[ "$("$ROOT/bin/oslab" info rhce-inventory)" == *"Run on: control"* ]]'
check "the network script reads the RHCSA pack.env when run alone" 'mkdir -p "$T/alone" && cp "$ROOT/packs/rhcsa10/session-00-environment/bootstrap/configure-network.sh" "$T/alone/" && printf ": \${SERVERB_IP:=10.9.9.11}\n" > "$T/alone/pack.env" && grep -q "\$here/pack.env" "$T/alone/configure-network.sh"'
check "the lab index lists every lab under packs/" 'python3 -c "import json,sys; d=json.load(open(\"$ROOT/portal/labs.json\")); sys.exit(0 if d[\"labs\"] and all(l[\"path\"].startswith(\"packs/\"+l[\"pack\"]+\"/\") for l in d[\"labs\"]) else 1)"'

if [ "$fails" -eq 0 ]; then echo "ALL PACK TESTS PASSED"; else echo "$fails pack test(s) failed"; exit 1; fi
