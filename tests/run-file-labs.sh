#!/usr/bin/env bash
# Offline test of the file-handling labs. ssh is replaced by tests/mockbin/ssh and
# the "student home" is a temporary directory, so nothing outside it is touched.
# It cannot test labs that need real VMs (registration, storage, SELinux, ...).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
export PATH="$HERE/mockbin:$ROOT/bin:$PATH"
export HOME
HOME="$(mktemp -d)"
trap 'rm -rf "$HOME"' EXIT

failures=0
run_lab() {
  local lab="$1" graded="$2"
  local dir
  dir="$(ls -d "$ROOT"/packs/rhcsa10/session-*/labs/"$lab")"
  echo "=== $lab"
  oslab start "$lab" >/dev/null
  if [ "$graded" = yes ]; then
    # Before solving, grading must fail.
    if oslab grade "$lab" >/dev/null 2>&1; then
      echo "  grade passed BEFORE solving: test failure"; failures=$((failures + 1))
    fi
  fi
  bash "$dir/solution.sh" >/dev/null
  if [ "$graded" = yes ]; then
    oslab grade "$lab" || { echo "  grade failed after solving: test failure"; failures=$((failures + 1)); }
  fi
  oslab finish "$lab" >/dev/null
}

run_lab files-manage no
run_lab files-links no
run_lab files-review yes

# Extra checks for the guided exercises (they have no grade.sh).
oslab start files-manage >/dev/null
bash "$ROOT/packs/rhcsa10/session-01/labs/files-manage/solution.sh" >/dev/null
[ "$(ls "$HOME/media/archive/music-backup" | wc -l)" -eq 3 ] || { echo "files-manage: music-backup should hold 3 tracks"; failures=$((failures + 1)); }
[ -f "$HOME/media/pictures/cover.png" ] && [ ! -e "$HOME/obsolete-notes.txt" ] || { echo "files-manage: rename/delete failed"; failures=$((failures + 1)); }
oslab finish files-manage >/dev/null

oslab start files-links >/dev/null
bash "$ROOT/packs/rhcsa10/session-01/labs/files-links/solution.sh" >/dev/null
[ "$(cat "$HOME/backup/report.hard")" = "$(printf 'Quarterly report v1\nReviewed')" ] || { echo "files-links: hard link lost old data"; failures=$((failures + 1)); }
[ "$(cat "$HOME/backup/report.sym")" = "Quarterly report v2" ] || { echo "files-links: symlink should show v2"; failures=$((failures + 1)); }
oslab finish files-links >/dev/null

if [ "$failures" -eq 0 ]; then echo "ALL OFFLINE TESTS PASSED"; else echo "$failures FAILURE(S)"; exit 1; fi
