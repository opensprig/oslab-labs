#!/usr/bin/env python3
"""Write portal/labs.json: the index the learning portal reads to find each lab's portal.json.

Each lab folder (session-NN/labs/NAME, the folder with lab.conf) has a portal.json with the text of its lab page in
the learning portal: title, introduction, snapshot reminder and steps. In Studio, "Sync from the lab kit" reads it
through this index. Run this after adding or moving a lab:   python3 tools/portal-index.py
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def labs():
    out = []
    for session in sorted(os.listdir(ROOT)):
        labs_dir = os.path.join(ROOT, session, "labs")
        if not session.startswith("session-") or not os.path.isdir(labs_dir):
            continue
        for name in sorted(os.listdir(labs_dir)):
            if os.path.isfile(os.path.join(labs_dir, name, "lab.conf")):
                out.append({"key": name, "session": session, "path": "%s/labs/%s/portal.json" % (session, name)})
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
