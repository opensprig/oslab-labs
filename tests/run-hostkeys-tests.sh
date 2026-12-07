#!/usr/bin/env bash
# Offline tests of lib/hostkeys.sh: the SSH config block and remembering the lab machines' fingerprints.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export OSLAB_ROOT="$ROOT"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
export HOME="$WORK/home"; mkdir -p "$HOME/.ssh" "$WORK/bin"
failures=0
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; failures=$((failures + 1)); fi; }

# Stand-ins: servera and workstation answer with a key, serverb is down; ssh-keygen -F finds an address in known_hosts.
cat > "$WORK/bin/ssh-keyscan" <<'S'
#!/bin/bash
for a; do ip="$a"; done
case "$ip" in 172.25.250.9|172.25.250.10) echo "# $ip:22 SSH-2.0-OpenSSH"; echo "$ip ssh-ed25519 AAAAkey$ip" ;; esac
S
cat > "$WORK/bin/ssh-keygen" <<'S'
#!/bin/bash
while [ $# -gt 0 ]; do case "$1" in -F) ip="$2"; shift ;; -f) f="$2"; shift ;; esac; shift; done
grep -q "[, ]$ip\b\|,$ip " "$f" 2>/dev/null
S
chmod +x "$WORK/bin/"*
export PATH="$WORK/bin:$PATH"
run() { bash -c '. "$OSLAB_ROOT/lib/env.sh"; . "$OSLAB_ROOT/lib/hostkeys.sh"; "$@"' _ "$@"; }

echo "=== ssh config"
run add_lab_ssh_config
cfg="$(cat "$HOME/.ssh/config")"
check "covers short, full name and address" '[[ "$cfg" == *"Host workstation workstation.lab.example.com 172.25.250.9 servera servera.lab.example.com 172.25.250.10 serverb serverb.lab.example.com 172.25.250.11"* ]]'
check "accepts new fingerprints" '[[ "$cfg" == *"StrictHostKeyChecking accept-new"* ]]'
run add_lab_ssh_config
check "added only once" '[ "$(grep -c "opensprig lab machines" "$HOME/.ssh/config")" = 1 ]'
printf 'Host other\n    User x\n' > "$HOME/.ssh/config"
run add_lab_ssh_config
check "keeps an existing config" 'grep -q "^Host other" "$HOME/.ssh/config" && grep -q "opensprig lab machines" "$HOME/.ssh/config"'

echo "=== fingerprints"
out="$(run learn_lab_host_keys)"
kh="$(cat "$HOME/.ssh/known_hosts")"
check "servera remembered under all its names" '[[ "$kh" == *"servera,servera.lab.example.com,172.25.250.10 ssh-ed25519 AAAAkey172.25.250.10"* ]]'
check "workstation remembered" '[[ "$kh" == *"workstation,workstation.lab.example.com,172.25.250.9 ssh-ed25519"* ]]'
check "a machine that is down is skipped" '[[ "$kh" != *"172.25.250.11"* ]] && [[ "$out" != *serverb* ]]'
check "comment lines are not stored" '! grep -q "^#" "$HOME/.ssh/known_hosts"'
before="$(md5sum < "$HOME/.ssh/known_hosts")"
run learn_lab_host_keys >/dev/null
check "known machines are left alone" '[ "$(md5sum < "$HOME/.ssh/known_hosts")" = "$before" ]'

echo "=== one-VM lab"
export HOME="$WORK/single"; mkdir -p "$HOME/.ssh"
: > "$WORK/scanned"
cat > "$WORK/bin/ssh-keyscan" <<S
#!/bin/bash
for a; do ip="\$a"; done
echo "\$ip" >> "$WORK/scanned"
case "\$ip" in 172.25.250.10) echo "\$ip ssh-ed25519 AAAAkey\$ip" ;; esac
S
chmod +x "$WORK/bin/ssh-keyscan"
LAB_MODE=single SERVERA_IP=172.25.250.10 run add_lab_ssh_config
cfg="$(cat "$HOME/.ssh/config")"
check "config: all names, only servera's address" '[[ "$cfg" == *"Host workstation workstation.lab.example.com 172.25.250.10 servera servera.lab.example.com serverb serverb.lab.example.com"* ]] && [[ "$cfg" != *172.25.250.9* ]] && [[ "$cfg" != *172.25.250.11* ]]'
out="$(LAB_MODE=single SERVERA_IP=172.25.250.10 run learn_lab_host_keys)"
kh="$(cat "$HOME/.ssh/known_hosts")"
check "only servera's address is scanned" '[ "$(sort -u "$WORK/scanned")" = 172.25.250.10 ]'
check "one key stored under all three names" '[ "$(grep -c . "$HOME/.ssh/known_hosts")" = 1 ] && ( for n in workstation servera serverb workstation.lab.example.com serverb.lab.example.com 172.25.250.10; do [[ ",${kh%% *}," == *",$n,"* ]] || exit 1; done )'
check "the message names this VM" '[[ "$out" == *"this VM (172.25.250.10)"* ]]'

echo
[ "$failures" = 0 ] && echo "All host key tests passed." || { echo "$failures host key test(s) failed."; exit 1; }
