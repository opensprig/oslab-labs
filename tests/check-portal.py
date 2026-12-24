#!/usr/bin/env python3
"""Check the lab pages kept in the kit (portal.json in each lab folder) before they reach the learning portal.

- Each portal.json follows the portal's rules for a lab (the same limits Studio enforces), with the folder name as key.
- Every step id that a grade.sh names with `task ID...` exists as a hands-on step, so the portal can tick it.
- lab.conf SNAPSHOT="yes" and the page's snapshot reminder agree.
- portal/labs.json is up to date (python3 tools/portal-index.py).
Run: python3 tests/check-portal.py
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ID_RE = re.compile(r"^[a-z0-9_-]{1,40}$")
KINDS = {"task", "question", "answer", "info"}
STEP_KEYS = {"id", "kind", "title", "details", "hint", "solution", "options", "answer", "expected", "points", "optional"}
problems = []


def bad(where, what):
    problems.append("%s: %s" % (os.path.relpath(where, ROOT), what))


def text(v, lo, hi):
    return isinstance(v, str) and lo <= len(v) <= hi


def check_lab(lab_dir):
    path = os.path.join(lab_dir, "portal.json")
    key = os.path.basename(lab_dir)
    if not os.path.isfile(path):
        return bad(lab_dir, "portal.json is missing")
    try:
        doc = json.load(open(path, encoding="utf-8"))
    except ValueError as e:
        return bad(path, "not valid JSON (%s)" % e)
    if doc.get("format") != 1:
        bad(path, "format must be 1")
    if doc.get("key") != key:
        bad(path, "key must be the folder name %r" % key)
    if not text(doc.get("title"), 3, 120):
        bad(path, "title needs 3 to 120 characters")
    if not isinstance(doc.get("instructions", ""), str) or len(doc.get("instructions", "")) > 20000:
        bad(path, "instructions must be text (at most 20000 characters)")
    if not isinstance(doc.get("snapshot_first"), bool):
        bad(path, "snapshot_first must be true or false")
    d = doc.get("duration_minutes")
    if d is not None and not (isinstance(d, int) and not isinstance(d, bool) and 5 <= d <= 480):
        bad(path, "duration_minutes must be null or 5 to 480")
    steps = doc.get("steps")
    if not isinstance(steps, list) or not 1 <= len(steps) <= 30:
        return bad(path, "steps must be a list of 1 to 30 steps")
    grade_tags = set()
    if os.path.isfile(os.path.join(lab_dir, "grade.sh")):
        for line in open(os.path.join(lab_dir, "grade.sh"), encoding="utf-8"):
            m = re.match(r"^\s*task\s+(.+?)\s*$", line)
            if m:
                grade_tags.update(m.group(1).split())
    ids = []
    for i, s in enumerate(steps, 1):
        where = "%s step %d" % (os.path.relpath(path, ROOT), i)
        if not isinstance(s, dict):
            problems.append(where + ": must be an object"); continue
        extra = set(s) - STEP_KEYS
        if extra:
            problems.append(where + ": unknown fields %s" % ", ".join(sorted(extra)))
        if not isinstance(s.get("id"), str) or not ID_RE.match(s["id"]):
            problems.append(where + ": id must be 1 to 40 lowercase letters, digits, - or _")
        ids.append(s.get("id"))
        if s.get("kind", "task") not in KINDS:
            problems.append(where + ": kind must be task, question, answer or info")
        if not text(s.get("title"), 1, 160):
            problems.append(where + ": title needs 1 to 160 characters")
        for field, limit in (("details", 6000), ("hint", 1000), ("solution", 1500)):
            if field in s and not text(s[field], 0, limit):
                problems.append(where + ": %s must be text of at most %d characters" % (field, limit))
        if "expected" in s and not text(s["expected"], 0, 1000):
            problems.append(where + ": expected must be text of at most 1000 characters")
        if "points" in s and (not isinstance(s["points"], int) or isinstance(s["points"], bool) or not 0 <= s["points"] <= 100):
            problems.append(where + ": points must be a whole number from 0 to 100")
        if "optional" in s and not isinstance(s["optional"], bool):
            problems.append(where + ": optional must be true or false")
        if s.get("optional") is True and s.get("id") in grade_tags:
            problems.append(where + ": a step graded by grade.sh (task %s) cannot be optional" % s.get("id"))
        if s.get("kind", "task") == "task" and isinstance(s.get("solution"), str):
            # The portal shows every other solution line as a command to copy and run: notes start with #,
            # keys typed inside an editor with > (same rule as solutionWarnings in the portal).
            for line in s["solution"].split("\n"):
                line = line.strip()
                if re.match(r"^[A-Z][a-z]+ (the|to|a|an|this|each|it)\b", line) or re.match(r"^\((or|e\.g\.|optional|see)\b", line, re.I) or re.match(r"^[a-z]+(:[A-Za-z]+){3,}$", line):
                    problems.append(where + ": solution line %r is not a command; start it with # (note) or > (keys in an editor)" % line)
        if s.get("kind") == "question":
            opts = s.get("options")
            ok = isinstance(opts, list) and 2 <= len(opts) <= 6 and all(text(o.strip() if isinstance(o, str) else o, 1, 200) for o in opts)
            if not ok or not isinstance(s.get("answer"), int) or not 0 <= s["answer"] < len(opts or []):
                problems.append(where + ": a question needs 2 to 6 choices and the index of the right one")
    if len(set(ids)) != len(ids):
        bad(path, "step ids must be unique")
    hands_on = {s.get("id") for s in steps if isinstance(s, dict) and s.get("kind", "task") == "task"}
    grade = os.path.join(lab_dir, "grade.sh")
    if os.path.isfile(grade):
        for n, line in enumerate(open(grade, encoding="utf-8"), 1):
            m = re.match(r"^\s*task\s+(.+?)\s*$", line)
            if not m:
                continue
            for tag in m.group(1).split():
                if tag not in hands_on:
                    problems.append("%s line %d: task %s is not a hands-on step in portal.json" % (os.path.relpath(grade, ROOT), n, tag))
    conf = open(os.path.join(lab_dir, "lab.conf"), encoding="utf-8").read()
    snap = bool(re.search(r'^SNAPSHOT="?yes"?\s*(#.*)?$', conf, re.M))
    if isinstance(doc.get("snapshot_first"), bool) and snap != doc["snapshot_first"]:
        bad(path, "snapshot_first must match SNAPSHOT in lab.conf (%s)" % ("yes" if snap else "no"))
    return None


def main():
    count = 0
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    index = __import__("portal-index")
    keys = {}
    for pack, _session, rel in index.lab_folders():
        check_lab(os.path.join(ROOT, rel))
        count += 1
        name = os.path.basename(rel)
        if name in keys:
            problems.append("lab name %s is used by both %s and %s: lab names must be unique across packs" % (name, keys[name], pack))
        keys[name] = pack
    if subprocess.call([sys.executable, os.path.join(ROOT, "tools", "portal-index.py"), "--check"]) != 0:
        problems.append("portal/labs.json is out of date")
    for p in problems:
        print("  PROBLEM " + p)
    print("%d labs checked, %d problem(s)" % (count, len(problems)))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
