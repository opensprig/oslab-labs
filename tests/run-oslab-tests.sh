#!/usr/bin/env bash
# Offline tests of oslab itself: sending results to the learning portal (a local stand-in, tests/mock-portal.py),
# login, status and logout, and `oslab verify` on the labs that run without VMs. ssh is replaced by
# tests/mockbin/ssh and the "student home" is a temporary directory, so nothing outside it is touched.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export PATH="$HERE/mockbin:$ROOT/bin:$PATH"
WORK="$(mktemp -d)"
export HOME="$WORK/home" OSLAB_CONFIG_DIR="$WORK/config" OSLAB_VERIFY_DIR="$WORK/verify" VERIFY_REMOTE_DIR="$WORK" OSLAB_STATE_DIR="$WORK/state"
mkdir -p "$HOME"
python3 "$HERE/mock-portal.py" "$WORK/port" "$WORK/runs.jsonl" "$WORK/closed" "$WORK/actions.json" &
MOCK=$!
trap 'kill $MOCK 2>/dev/null; rm -rf "$WORK"' EXIT
for _ in $(seq 50); do [ -s "$WORK/port" ] && break; sleep 0.1; done
export OSLAB_PORTAL_URL="http://127.0.0.1:$(cat "$WORK/port")"

failures=0
check() { if eval "$2"; then echo "  ok   $1"; else echo "  FAIL $1"; failures=$((failures + 1)); fi; }
runs() { [ -f "$WORK/runs.jsonl" ] && wc -l < "$WORK/runs.jsonl" | tr -d ' ' || echo 0; }
last() { tail -n 1 "$WORK/runs.jsonl" | python3 -c "import json,sys; r=json.load(sys.stdin); print($1)"; }

echo "=== not linked: grade works and sends nothing"
oslab start files-review >/dev/null
out="$(oslab grade files-review 2>&1 || true)"
check "grade prints the login tip" '[[ "$out" == *"oslab login"* ]]'
check "nothing was sent" '[ "$(runs)" = 0 ]'
oslab finish files-review >/dev/null

echo "=== login, status"
out="$(oslab login </dev/null 2>&1 || true)"
check "login without an email shows how to use it" '[[ "$out" == *"Usage: oslab login EMAIL"* ]] && [ ! -f "$OSLAB_CONFIG_DIR/token" ]'
out="$(oslab login not-an-email 2>&1 || true)"
check "login refuses a wrong email" '[[ "$out" == *"is not an email address"* ]] && [ ! -f "$OSLAB_CONFIG_DIR/token" ]'
out="$(oslab login " Student@Example.com " 2>&1)"
check "login asks that account to approve" '[[ "$out" == *"Sign in as student@example.com"* ]]'
check "login links the workstation" '[[ "$out" == *"Linked to Test Student (st"*"@example.com)"* ]]'
check "token file is private" '[ "$(stat -c %a "$OSLAB_CONFIG_DIR/token")" = 600 ]'
check "status shows the account" 'oslab status | grep >/dev/null "Linked to Test Student (st.*@example.com)"'
check "login again says it is linked" 'oslab login student@example.com | grep >/dev/null "already linked to Test Student"'

echo "=== linked: grade sends its results"
oslab start files-review >/dev/null
if oslab grade files-review >/dev/null 2>&1; then echo "  FAIL grade passed before the solution"; failures=$((failures + 1)); fi
check "a failing grade was sent" '[ "$(runs)" = 1 ] && [ "$(last "r[\"kind\"],r[\"rc\"]")" = "grade 1" ]'
check "it lists every check" '[ "$(last "len(r[\"checks\"])")" = 12 ]'
check "it names the lab" '[ "$(last "r[\"lab\"]")" = files-review ]'
check "each check names its step" '[ "$(last "r[\"checks\"][0][\"k\"]+\" \"+r[\"checks\"][5][\"k\"]")" = "dirs invoices" ]'
bash "$ROOT/packs/rhcsa10/session-01/labs/files-review/solution.sh" >/dev/null
out="$(oslab grade files-review 2>&1)"
check "a passing grade was sent" '[ "$(runs)" = 2 ] && [ "$(last "sum(c[\"r\"]==\"PASS\" for c in r[\"checks\"])")" = 12 ]'
check "grade says where the results are" '[[ "$out" == *"Results sent to your lab page"* ]] && [[ "$out" == *"Lab complete"* ]]'
check "client details are sent" '[ "$(last "r[\"client\"][\"oslab\"]")" = 2.0.0 ] && [ "$(last "r[\"client\"][\"pack\"]")" = rhcsa10 ]'
touch "$WORK/closed"
out="$(oslab grade files-review 2>&1)"
check "a lab that is not open yet keeps the grade but is not recorded" '[[ "$out" == *"results not sent: This opens on 05 Dec 2026"* ]] && [ "$(runs)" = 2 ]'
rm -f "$WORK/closed"
oslab finish files-review >/dev/null

echo "=== connect: Start, Check, Finish, Verify and Check my lab from the portal"
cat > "$WORK/actions.json" <<'JSON'
[{"id": "a1", "lab": "files-review", "kind": "start", "pack": "rhcsa10"},
 {"id": "a2", "lab": "files-review", "kind": "check", "pack": "rhcsa10"},
 {"id": "a3", "lab": "files-review", "kind": "finish", "pack": "rhcsa10"},
 {"id": "a4", "lab": "no-such-lab", "kind": "start"},
 {"id": "a5", "lab": "files-review; rm -rf ~", "kind": "start"},
 {"id": "a6", "lab": "files-review", "kind": "reboot"},
 {"id": "a7", "lab": "files-review", "kind": "verify", "pack": "rhcsa10"},
 {"id": "a8", "lab": "rhcsa10", "kind": "doctor", "pack": "rhcsa10"},
 {"id": "a9", "lab": "rhce99", "kind": "doctor", "pack": "rhce99"}]
JSON
before="$(runs)"; grades_before="$(grep -c '"kind": "grade"' "$WORK/runs.jsonl")"
out="$(OSLAB_CONNECT_MAX_ACTIONS=9 timeout 300 oslab connect --foreground 2>&1)" || { echo "$out"; failures=$((failures + 1)); }
done_rc() { python3 -c "import json,sys; print([json.loads(l)['rc'] for l in open(sys.argv[1]) if json.loads(l)['id']==sys.argv[2]][0])" "$WORK/runs-done.jsonl" "$1"; }
check "connect says who it is connected as" '[[ "$out" == *"Connected to "*"as Test Student (st"* ]]'
check "start ran oslab start" '[[ "$out" == *"From your lab page: oslab start files-review"* ]] && [ "$(done_rc a1)" = 0 ]'
grades() { grep -c '"kind": "grade"' "$WORK/runs.jsonl"; }
check "check ran oslab grade and sent its results" '[ "$(done_rc a2)" = 1 ] && [ "$(grep -c "\"kind\": \"grade\"" "$WORK/runs.jsonl")" = $((grades_before + 1)) ]'
check "finish ran oslab finish" '[ "$(done_rc a3)" = 0 ]'
check "a lab missing from this copy is reported" '[ "$(done_rc a4)" = 127 ]'
check "anything but a lab name is refused" '[ "$(done_rc a5)" = 2 ] && [ "$(done_rc a6)" = 2 ] && [ -d "$HOME" ]'
check "the output of a failed action is reported" 'grep -q "not in your copy of the labs" "$WORK/runs-done.jsonl"'
check "it tells the portal what it can do" '[ "$(cat "$WORK/runs-caps.json")" = "[\"doctor\", \"verify\", \"live\", \"packs\"]" ]'
check "verify ran oslab verify with --yes" '[[ "$out" == *"From your lab page: oslab verify files-review --yes"* ]] && [ "$(done_rc a7)" = 0 ]'
check "Check my lab ran oslab doctor --check" '[[ "$out" == *"From your lab page: oslab doctor --check"* ]] && [[ "$out" != *"Fixing"* ]]'
check "doctor reported its pack" '[ "$(python3 -c "import json; print(json.loads(open(\"$WORK/runs-doctor.jsonl\").readlines()[-1])[\"client\"][\"pack\"])")" = rhcsa10 ]'
check "a lab pack missing from this copy is reported" '[ "$(done_rc a9)" = 127 ] && grep -q "The lab pack rhce99 is not in your copy" "$WORK/runs-done.jsonl"'
check "output was sent live while the actions ran" '[ -s "$WORK/runs-progress.jsonl" ] && python3 -c "import json,sys; c=[json.loads(l) for l in open(sys.argv[1])]; t=\"\".join(x[\"chunk\"] for x in c if x[\"id\"]==\"a2\"); sys.exit(0 if \"[ FAIL ]\" in t else 1)" "$WORK/runs-progress.jsonl"'
check "the VM keeps a log of what ran" 'grep -q "From your lab page: oslab grade files-review" "$WORK/state/connect.log" && grep -q "\[ FAIL \]" "$WORK/state/connect.log"'
check "oslab watch shows that log" 'oslab watch | grep -q "The lab pack rhce99 is not in your copy"'

echo "=== connect in the background (no systemd here: nohup), status and stop"
out="$(OSLAB_NO_SYSTEMD=yes oslab connect --status 2>&1 || true)"
check "status says it is not running" '[[ "$out" == *"is not running"* ]]'
: > "$WORK/actions.json.empty"; echo "[]" > "$WORK/actions.json"
out="$(OSLAB_NO_SYSTEMD=yes timeout 20 oslab connect </dev/null 2>&1 || true)"
check "connect starts it in the background and shows its log" '[[ "$out" == *"runs in the background until the next reboot"* ]] && [[ "$out" == *"Connected to"* || -s "$WORK/state/connect.log" ]]'
sleep 2
check "it keeps running in the background" 'OSLAB_NO_SYSTEMD=yes oslab connect --status | grep -q "runs in the background"'
out="$(OSLAB_NO_SYSTEMD=yes oslab connect 2>&1 </dev/null || true)"
check "a second connect does not start another" '[[ "$out" == *"already running in the background"* ]]'
check "stop stops it" 'OSLAB_NO_SYSTEMD=yes oslab connect --stop | grep -q "oslab connect stopped" && ! OSLAB_NO_SYSTEMD=yes oslab connect --status >/dev/null'
exec 9>"$OSLAB_CONFIG_DIR/connect.lock"; flock -n 9
out="$(timeout 10 oslab connect --foreground 2>&1 || true)"
exec 9>&-
check "connect does not run twice on one workstation" '[[ "$out" == *"already running"* ]]'

echo "=== doctor: the environment check reaches the dashboard"
out="$(oslab doctor 2>&1 || true)"
check "doctor runs the environment check" '[[ "$out" == *"Checking the OpenSprig RHCSA lab"* ]]'
check "doctor sends every check" '[ -s "$WORK/runs-doctor.jsonl" ] && [ "$(python3 -c "import json; r=json.loads(open(\"$WORK/runs-doctor.jsonl\").readline()); print(len(r[\"checks\"]) > 5 and \"client\" in r)")" = True ]'
check "doctor says where to look" '[[ "$out" == *"your dashboard"* ]]'

echo "=== doctor fixes what it can, then checks again"
FIXLOG="$WORK/fix-calls"; : > "$FIXLOG"
printf '#!/usr/bin/env bash\necho "fix-node $1 domain=${LAB_DOMAIN:-unset} local=${OSLAB_LOCAL:-no}" >> %q\necho "  [ FIXED ] $1: something"\n' "$FIXLOG" > "$WORK/fix-node-stub.sh"
mkdir -p "$WORK/names"
printf '#!/bin/sh\ncase "$2" in workstation|servera|serverb) echo "172.25.250.10 $2"; exit 0 ;; esac\nexec /usr/bin/getent "$@"\n' > "$WORK/names/getent"; chmod +x "$WORK/names/getent"
out="$(LAB_USER=nobody-here oslab doctor --fix 2>&1 || true)"
check "it fixes only as the lab user" '[[ "$out" == *"run '"'"'oslab doctor'"'"' as nobody-here"* ]] && [ ! -s "$FIXLOG" ]'
export OSLAB_DOCTOR_ANY_USER=yes   # the tests run as another user than student
before="$(wc -l < "$WORK/runs-doctor.jsonl")"
out="$(PATH="$WORK/names:$PATH" OSLAB_FIX_NODE="$WORK/fix-node-stub.sh" oslab doctor --fix 2>&1 || true)"
check "it fixes this VM as root, with the lab settings" 'grep -q "fix-node workstation domain=lab.example.com local=yes" "$FIXLOG"'
check "it fixes servera and serverb over SSH" 'grep -q "fix-node servera domain=lab.example.com local=no" "$FIXLOG" && grep -q "fix-node serverb domain=lab.example.com" "$FIXLOG"'
check "it checks again and sends only that result" '[ "$(grep -c "Checking the OpenSprig RHCSA lab" <<<"$out")" = 2 ] && [ "$(wc -l < "$WORK/runs-doctor.jsonl")" = $((before + 1)) ]'
check "it shows what it fixed" '[[ "$out" == *"[ FIXED ] servera: something"* ]]'
: > "$FIXLOG"
out="$(OSLAB_FIX_NODE="$WORK/fix-node-stub.sh" oslab doctor --check 2>&1 || true)"
check "--check only checks" '[[ "$out" != *"Fixing"* ]] && [ ! -s "$FIXLOG" ]'
out="$(OSLAB_FIX_NODE="$WORK/fix-node-stub.sh" oslab doctor </dev/null 2>&1 || true)"
check "without a terminal it says how to fix, and changes nothing" '[[ "$out" == *"oslab doctor --fix"* ]] && [ ! -s "$FIXLOG" ]'
check "later needs are shown but not counted" '[[ "$out" == *"[ INFO ]"*"register-system"* ]]'
out="$(PATH="$WORK/names:$PATH" OSLAB_FIX_NODE="$WORK/fix-node-stub.sh" LAB_MODE=single LAB_USER="$(id -un)" oslab doctor --fix 2>&1 || true)"
check "one-VM lab: only this VM is fixed" '[ "$(cat "$FIXLOG")" = "fix-node single domain=lab.example.com local=yes" ]'

unset OSLAB_DOCTOR_ANY_USER

echo "=== the per-VM fixer (fix-node.sh)"
check "fix-node tests pass" 'bash "$ROOT/tests/run-fix-node-tests.sh" >/dev/null'

echo "=== verify"
verifies_before="$(grep -c '"kind": "verify"' "$WORK/runs.jsonl")"
out="$(oslab verify files-review vim-edit files-manage files-links --yes 2>&1)" || { echo "$out"; failures=$((failures + 1)); }
check "four labs pass" '[ "$(grep -cE "^(files-review|vim-edit|files-manage|files-links) +PASS" <<<"$out")" = 4 ]'
check "checks fail before the solution" '[[ "$out" == *"checks fail before the solution, as they should"* ]]'
check "a verify result per lab was sent" '[ "$(grep -c "\"kind\": \"verify\"" "$WORK/runs.jsonl")" = $((verifies_before + 4)) ]'
check "steps are sent" '[ "$(last "len(r[\"steps\"])")" -ge 4 ]'
out="$(oslab verify register-system --yes --no-send 2>&1)"
check "a lab that needs a person is MANUAL" 'grep -qE "^register-system +MANUAL" <<<"$out"'
check "verify refuses without --yes when not interactive" '! oslab verify files-review </dev/null >/dev/null 2>&1'

echo "=== solution extraction"
. "$ROOT/lib/verify.sh"
ex="$(verify_solution "$ROOT/packs/rhcsa10/session-03/labs/users-groups-passwords")"
check "walkthrough runs on servera" '[ "$(head -n1 <<<"$ex")" = servera ]'
check "keeps the commands typed on servera" 'grep -q "sudo groupadd -g 30000 developers" <<<"$ex"'
check "leaves out oslab and ssh" '! grep -qE "^(oslab|ssh) " <<<"$ex"'
check "register-system needs a person" '! verify_solution "$ROOT/packs/rhcsa10/session-01/labs/register-system" >/dev/null'

echo "=== one-VM lab: the labs run on this VM, without ssh"
mkdir -p "$WORK/nossh"
printf '#!/bin/sh\necho "ssh was used" >&2\nexit 99\n' > "$WORK/nossh/ssh"; chmod +x "$WORK/nossh/ssh"
single() { PATH="$WORK/nossh:$PATH" LAB_MODE=single LAB_USER="$(id -un)" "$@"; }
out="$(single oslab start files-review 2>&1)" || true
check "start runs here" '[[ "$out" != *"ssh was used"* ]] && [[ "$out" == *"is ready"* ]]'
out="$(single oslab grade files-review 2>&1 || true)"
check "grade runs here and fails before the solution" '[[ "$out" != *"ssh was used"* ]] && [[ "$out" == *"[ FAIL ]"* ]]'
( cd "$HOME" && single bash "$ROOT/packs/rhcsa10/session-01/labs/files-review/solution.sh" >/dev/null 2>&1 ) || true
out="$(single oslab grade files-review 2>&1 || true)"
check "grade passes after the solution" '[[ "$out" == *"12 of 12 checks passed"* ]]'
out="$(single oslab finish files-review 2>&1)" || true
check "finish runs here" '[[ "$out" != *"ssh was used"* ]]'
out="$(PATH="$WORK/nossh:$PATH" LAB_MODE=single LAB_USER=nobody-here oslab start files-review 2>&1 || true)"
check "it refuses to run as another user" '[[ "$out" == *"Run oslab as nobody-here on this VM"* ]]'
out="$(single oslab doctor 2>&1 || true)"
check "doctor checks the one VM" '[[ "$out" == *"Checking the OpenSprig RHCSA lab (one VM)"* ]] && [[ "$out" == *"points to this VM"* ]] && [[ "$out" != *"ssh was used"* ]]'
check "config shows the lab size" 'single oslab config | grep >/dev/null "LAB_MODE.*single"'
# (in a subshell: common.sh has its own check, pass and fail)
lp() { bash -c '. "$1/lib/common.sh"; lab_part "$2" "$3"' _ "$ROOT" "$1" "$2"; }
check "partition names for sd and NVMe disks" '[ "$(lp /dev/sdb 1)" = /dev/sdb1 ] && [ "$(lp /dev/nvme0n2 2)" = /dev/nvme0n2p2 ] && [ "$(lp /dev/vdb 1)" = /dev/vdb1 ]'

echo "=== a check that needs sudo says when sudo asks for a password"
mkdir -p "$WORK/pwsudo"
printf '#!/bin/sh\necho "sudo: a password is required" >&2\nexit 1\n' > "$WORK/pwsudo/sudo"; chmod +x "$WORK/pwsudo/sudo"
out="$(PATH="$WORK/pwsudo:$PATH" bash -c '. "$1/lib/common.sh"; check_sudo_on "httpd runs" servera true; check_sudo_on "sshd runs" servera true' _ "$ROOT" 2>&1 || true)"
check "the failed check names the cause" '[[ "$out" == *"[ FAIL ] httpd runs (sudo on servera asks for a password)"* ]]'
check "the fix is printed once" '[ "$(grep -c "NOPASSWD" <<<"$out")" = 1 ]'
out="$(bash -c '. "$1/lib/common.sh"; check_sudo_on "a real failure" servera false' _ "$ROOT" 2>&1 || true)"
check "other failures stay plain" '[[ "$out" == *"[ FAIL ] a real failure"* ]] && [[ "$out" != *"asks for a password"* ]]'

echo "=== lab pages for the portal (portal.json)"
check "every lab page follows the portal's rules and names the grade steps" 'python3 "$ROOT/tests/check-portal.py" >/dev/null'

echo "=== logout"
check "logout unlinks" 'oslab logout | grep >/dev/null "no longer linked" && [ ! -f "$OSLAB_CONFIG_DIR/token" ]'
check "status after logout" '! oslab status >/dev/null'

if [ "$failures" -eq 0 ]; then echo "ALL OSLAB TESTS PASSED"; else echo "$failures FAILURE(S)"; exit 1; fi
