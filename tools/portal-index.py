#!/usr/bin/env python3
"""Write portal/labs.json: the index the learning portal reads to find each lab's portal.json.

Each lab folder (session-NN/labs/NAME for RHCSA, packs/<pack>/session-NN/labs/NAME for the other lab packs: the
folder with lab.conf) has a portal.json with the text of its lab page in
the learning portal: title, introduction, snapshot reminder and steps. In Studio, "Sync from the lab kit" reads it
through this index. Run this after adding or moving a lab:   python3 tools/portal-index.py
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lab_folders():
    """(pack, session, folder path relative to ROOT) of every lab: RHCSA's in session-NN, other packs' in
    packs/<pack>/session-NN."""
    places = [("rhcsa10", "")]
    packs = os.path.join(ROOT, "packs")
    if os.path.isdir(packs):
        places += [(p, os.path.join("packs", p)) for p in sorted(os.listdir(packs)) if p != "rhcsa10" and os.path.isdir(os.path.join(packs, p))]
    for pack, base in places:
        where = os.path.join(ROOT, base)
        for session in sorted(os.listdir(where)):
            labs_dir = os.path.join(where, session, "labs")
            if not session.startswith("session-") or not os.path.isdir(labs_dir):
                continue
            for name in sorted(os.listdir(labs_dir)):
                if os.path.isfile(os.path.join(labs_dir, name, "lab.conf")):
                    yield pack, session, os.path.join(base, session, "labs", name)


def labs():
    out = []
    for pack, session, rel in lab_folders():
        out.append({"key": os.path.basename(rel), "pack": pack, "session": session, "path": rel.replace(os.sep, "/") + "/portal.json"})
    return out


def index_text():
    return json.dumps({"format": 1, "labs": labs()}, indent=2) + "\n"


if __name__ == "__main__":
    path = os.path.join(ROOT, "portal", "labs.json")
    if "--check" in sys.argv:
        current = open(path).read() if os.path.exists(path) else ""
        if current != index_text():
            print("portal/labs.json is out of date: run python3 tools/portal-index.py", file=sys.stderr)
            sys.exit(1)
        sys.exit(0)
    with open(path, "w") as f:
        f.write(index_text())
    print("Wrote portal/labs.json (%d labs)" % len(labs()))
