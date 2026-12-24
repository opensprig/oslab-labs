#!/usr/bin/env bash
# oslab verify - for instructors: run labs end to end with their own solutions, on practice VMs.
# Sourced by bin/oslab (it needs find_lab, load_conf and send_results from there, and `on` from
# lib/common.sh). Do not run this file directly.
#
# For each lab:
#   start   setup.sh must succeed
#   before  grade.sh must FAIL before the solution is applied (the checks notice undone work)
#   solve   the commands from solution.sh run on the lab's VM and must succeed
#   after   grade.sh must PASS: every check
#   finish  reset.sh must succeed (it is tried even when an earlier step failed)
#   again   setup.sh and reset.sh must succeed a second time, so the lab can be repeated
# "before" and "after" are skipped for labs without grade.sh. A lab whose walkthrough needs a person
# (for example it asks for a Red Hat login) is reported as MANUAL and not run.

VERIFY_STEP_TIMEOUT="${VERIFY_STEP_TIMEOUT:-900}"
VERIFY_REMOTE_DIR="${VERIFY_REMOTE_DIR:-/tmp}"

# verify_solution DIR : print the VM to run the solution on, then the solution's commands.
# Walkthroughs that start with "oslab start" and "ssh HOST" keep only the commands typed on HOST
# (up to the "oslab grade" line). Returns 3 when the walkthrough needs a person.
verify_solution() {
  local sol="$1/solution.sh" host
  [ -f "$sol" ] || return 4
  if grep -q 'subscription-manager register' "$sol"; then return 3; fi
  if grep -qE '^ssh [a-z][a-z0-9-]*[[:space:]]*$' "$sol"; then
    host="$(grep -m1 -E '^ssh [a-z][a-z0-9-]*[[:space:]]*$' "$sol" | awk '{print $2}')"
    printf '%s\n' "$host"
    awk 'f && /^oslab (grade|finish)/ {exit} f {print} !f && /^ssh [a-z][a-z0-9-]*[[:space:]]*$/ {f=1}' "$sol"
  else
    host="$(sed -n '2,4p' "$sol" | grep -oE 'Run on [A-Za-z]+' | head -n1 | awk '{print $3}')"
    # A machine of the active lab pack (RHCSA: workstation, servera, serverb; RHCE: control, node1, node2).
    case " ${LAB_HOSTS:-workstation servera serverb} " in *" $host "*) [ -n "$host" ] || return 3 ;; *) return 3 ;; esac
    printf '%s\n' "$host"
    sed '1{/^#!/d;}' "$sol"
  fi
}

# _vline STEP RESULT SECONDS NOTE : show one step and keep it for the portal.
_vline() {
  local label
  case "$1" in
    start)  label="start (setup.sh)" ;;
    before) label="checks before" ;;
    solve)  label="solution" ;;
    after)  label="checks after" ;;
    finish) label="finish (reset.sh)" ;;
    again)  label="start + finish again" ;;
    *)      label="$1" ;;
  esac
  printf '   %-21s %-5s %5ss  %s\n' "$label" "$2" "$3" "$4"
  printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" >> "$VSTEPS"
}

# _vscript DIR SCRIPT LOG [RESULTS] : run a lab script the way oslab does, with a time limit.
_vscript() {
  local dir="$1" script="$2" log="$3" res="${4:-}" limit=()
  [ -f "$dir/$script" ] || return 127
  command -v timeout >/dev/null 2>&1 && limit=(timeout "$VERIFY_STEP_TIMEOUT")
  printf '\n----- %s  %s\n' "$script" "$(date '+%H:%M:%S')" >> "$log"
  ( cd "$dir" && env OSLAB_RESULTS="$res" ${limit[@]+"${limit[@]}"} bash "./$script" ) >> "$log" 2>&1
}

# _vsolve HOST FILE LOG : copy the solution commands to the VM and run them there as the lab user.
_vsolve() {
  local host="$1" file="$2" log="$3" remote="$VERIFY_REMOTE_DIR/oslab-verify-$$.sh"
  printf '\n----- solution on %s  %s\n' "$host" "$(date '+%H:%M:%S')" >> "$log"
  on "$host" "cat > $remote" < "$file" >> "$log" 2>&1 || return 1
  on "$host" "timeout $VERIFY_STEP_TIMEOUT bash $remote < /dev/null; rc=\$?; rm -f $remote; exit \$rc" >> "$log" 2>&1
}

_vcount() { grep -c "^$1" "$2" 2>/dev/null || true; }

# verify_lab LAB : run one lab end to end. Sets VRESULT to PASS, FAIL or MANUAL.
verify_lab() {
  local name="$1" dir host graded=no ok=yes t0 rc p f fails
  VRESULT=FAIL
  dir="$(find_lab "$name")" || return 1
  load_conf "$dir"
  VLOG="$VDIR/$name.log"
  VSTEPS="$VDIR/$name.steps"
  : > "$VLOG"; : > "$VSTEPS"; : > "$VDIR/$name.before"; : > "$VDIR/$name.after"
  [ -f "$dir/grade.sh" ] && graded=yes
  printf '\n== %s: %s\n' "$name" "$TITLE"

  if ! verify_solution "$dir" > "$VDIR/$name.extract" 2>/dev/null; then
    _vline solve skip 0 "needs a person (for example a Red Hat login): run this lab by hand"
    VRESULT=MANUAL
    return 0
  fi
  host="$(head -n1 "$VDIR/$name.extract")"
  { echo 'set -euo pipefail'; echo 'cd ~'; tail -n +2 "$VDIR/$name.extract"; } > "$VDIR/$name.solution.sh"

  t0=$(date +%s)
  if _vscript "$dir" setup.sh "$VLOG"; then rc=0; else rc=$?; fi
  if [ "$rc" -eq 0 ]; then _vline start ok $(( $(date +%s) - t0 )) ""
  else _vline start fail $(( $(date +%s) - t0 )) "setup.sh stopped with exit code $rc"; ok=no; fi

  if [ "$ok" = yes ] && [ "$graded" = yes ]; then
    t0=$(date +%s)
    if _vscript "$dir" grade.sh "$VLOG" "$VDIR/$name.before"; then rc=0; else rc=$?; fi
    p="$(_vcount PASS "$VDIR/$name.before")"; f="$(_vcount FAIL "$VDIR/$name.before")"
    case "$rc" in
      1) _vline before ok $(( $(date +%s) - t0 )) "$f of $((p + f)) checks fail before the solution, as they should" ;;
      0) _vline before fail $(( $(date +%s) - t0 )) "all $p checks pass before the solution: they do not notice undone work"; ok=no ;;
      *) _vline before fail $(( $(date +%s) - t0 )) "grade.sh stopped with exit code $rc"; ok=no ;;
    esac
  fi

  if [ "$ok" = yes ]; then
    t0=$(date +%s)
    if _vsolve "$host" "$VDIR/$name.solution.sh" "$VLOG"; then _vline solve ok $(( $(date +%s) - t0 )) "ran on $host"
    else _vline solve fail $(( $(date +%s) - t0 )) "a solution command failed on $host (see the log)"; ok=no; fi
  fi

  if [ "$ok" = yes ] && [ "$graded" = yes ]; then
    t0=$(date +%s)
    if _vscript "$dir" grade.sh "$VLOG" "$VDIR/$name.after"; then rc=0; else rc=$?; fi
    p="$(_vcount PASS "$VDIR/$name.after")"; f="$(_vcount FAIL "$VDIR/$name.after")"
    if [ "$rc" -eq 0 ]; then _vline after ok $(( $(date +%s) - t0 )) "all $p checks pass"
    else
      fails="$(grep '^FAIL' "$VDIR/$name.after" | cut -f2 | head -n 3 | paste -sd ';' -)"
      _vline after fail $(( $(date +%s) - t0 )) "$f of $((p + f)) checks fail after the solution: $fails"
      ok=no
    fi
  fi

  t0=$(date +%s)
  if _vscript "$dir" reset.sh "$VLOG"; then _vline finish ok $(( $(date +%s) - t0 )) ""
  else _vline finish fail $(( $(date +%s) - t0 )) "reset.sh failed (see the log)"; ok=no; fi

  if [ "$ok" = yes ] && [ "${VQUICK:-no}" != yes ]; then
    t0=$(date +%s)
    if _vscript "$dir" setup.sh "$VLOG" && _vscript "$dir" reset.sh "$VLOG"; then
      _vline again ok $(( $(date +%s) - t0 )) "the lab can be repeated"
    else
      _vline again fail $(( $(date +%s) - t0 )) "a second start or finish failed (see the log)"; ok=no
    fi
  fi

  if [ "$ok" = yes ]; then VRESULT=PASS; fi
  return 0
}

# verify_main ARGS... : the `oslab verify` command.
verify_main() {
  local labs=() all=no yes=no send=yes session="" conf name s answer bad=0 started summary
  VQUICK=no
  while [ $# -gt 0 ]; do
    case "$1" in
      --all) all=yes ;;
      --session) [ $# -ge 2 ] || { echo "oslab verify: --session needs a number" >&2; return 2; }; session="$2"; shift ;;
      --quick) VQUICK=yes ;;
      --yes|-y) yes=yes ;;
      --no-send) send=no ;;
      -*) echo "oslab verify: unknown option $1" >&2; return 2 ;;
      *) labs+=("$1") ;;
    esac
    shift
  done
  if [ "$all" = yes ] || [ -n "$session" ]; then
    case "$session" in ''|*[!0-9]*) [ -z "$session" ] || { echo "oslab verify: --session needs a number" >&2; return 2; } ;; esac
    # --all and --session: the labs of the active lab pack.
    for conf in "$ROOT"/packs/"${OSLAB_PACK:-rhcsa10}"/session-*/labs/*/lab.conf; do
      [ -f "$conf" ] || continue
      s="$(basename "$(dirname "$(dirname "$(dirname "$conf")")")")"; s="${s#session-}"
      if [ -n "$session" ] && [ "$((10#$s))" -ne "$((10#$session))" ]; then continue; fi
      labs+=("$(basename "$(dirname "$conf")")")
    done
  fi
  if [ ${#labs[@]} -eq 0 ]; then
    echo "Usage: oslab verify LAB... | --session NN | --all   [--quick] [--yes] [--no-send]" >&2
    return 2
  fi
  for name in "${labs[@]}"; do find_lab "$name" >/dev/null || return 2; done

  if [ "$yes" != yes ]; then
    echo "oslab verify runs the setup, the solution and the clean-up of each lab on your lab VMs,"
    echo "so it changes them. Use practice VMs and take a snapshot first."
    echo "Labs: ${labs[*]}"
    if [ ! -t 0 ]; then echo "Add --yes to run it without this question." >&2; return 2; fi
    read -r -p "Continue? [y/N] " answer
    case "$answer" in y|Y|yes|YES) ;; *) echo "Nothing was changed."; return 1 ;; esac
  fi

  VDIR="${OSLAB_VERIFY_DIR:-$HOME/oslab-verify}/$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$VDIR"
  summary="$VDIR/summary.txt"
  printf '%-26s %-7s %s\n' LAB RESULT TITLE > "$summary"
  for name in "${labs[@]}"; do
    started=$(date +%s)
    verify_lab "$name" || VRESULT=FAIL
    printf '%-26s %-7s %s\n' "$name" "$VRESULT" "$TITLE" >> "$summary"
    [ "$VRESULT" = FAIL ] && bad=$((bad + 1))
    if [ "$send" = yes ] && [ "$VRESULT" != MANUAL ]; then
      send_results verify "$name" "$([ "$VRESULT" = PASS ] && echo 0 || echo 1)" "$VDIR/$name.after" "$started" "$VSTEPS"
    fi
  done
  echo
  cat "$summary"
  echo
  echo "Logs and the commands that ran: $VDIR"
  if [ "$bad" -eq 0 ]; then echo "Every lab passed."; return 0; fi
  echo "$bad lab(s) failed. Each log shows the output of every step."
  return 1
}
