#!/usr/bin/env python3
"""A stand-in for the learning portal's oslab API, for the offline tests. It approves a link on the
second poll, accepts results from the token it gave out, and writes every result to RUNS_FILE. While the
file CLOSED_FLAG exists, results are refused as for a lab that is not open yet."""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

RUNS_FILE = sys.argv[2]
CLOSED_FLAG = sys.argv[3] if len(sys.argv) > 3 else ""
STATE = {"polls": 0, "revoked": False, "email": ""}
TOKEN = "osl_test_token"


def mask(email):
    user, _, domain = email.partition("@")
    return u"%s\u2022\u2022\u2022@%s" % (user[:2], domain)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def answer(self, status, body):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def authorised(self):
        return self.headers.get("Authorization") == "Bearer " + TOKEN and not STATE["revoked"]

    def body(self):
        size = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(size) or b"{}")

    def do_GET(self):
        if self.path == "/api/public/oslab/whoami":
            if self.authorised():
                return self.answer(200, {"name": "Test Student", "since": "2026-12-04T10:00:00Z",
                                         "email_hint": mask(STATE["email"])})
            return self.answer(401, {"error": "not linked"})
        self.answer(404, {"error": "not found"})

    def do_POST(self):
        body = self.body()
        base = "http://127.0.0.1:%d" % self.server.server_port
        if self.path == "/api/public/oslab/device":
            assert body["client"]["oslab"], body
            if "email" not in body:
                return self.answer(400, {"error": "Update the lab kit first: run git -C ~/rhcsa10-labs pull"})
            STATE["email"] = body["email"]
            return self.answer(200, {"device_code": "dev-secret", "user_code": "BCDF-GHJK",
                                     "verification_uri": base + "/connect",
                                     "verification_uri_complete": base + "/connect?code=BCDF-GHJK",
                                     "expires_in": 60, "interval": 1})
        if self.path == "/api/public/oslab/token":
            STATE["polls"] += 1
            if body.get("device_code") != "dev-secret":
                return self.answer(200, {"status": "unknown"})
            if STATE["polls"] < 2:
                return self.answer(200, {"status": "pending"})
            STATE["revoked"] = False
            return self.answer(200, {"status": "approved", "access_token": TOKEN, "name": "Test Student",
                                     "email_hint": mask(STATE["email"])})
        if self.path == "/api/public/oslab/runs":
            if not self.authorised():
                return self.answer(401, {"error": "not linked"})
            if CLOSED_FLAG and os.path.exists(CLOSED_FLAG):
                return self.answer(403, {"error": "This opens on 05 Dec 2026 at 08:00 (Riyadh time)."})
            with open(RUNS_FILE, "a") as handle:
                handle.write(json.dumps(body) + "\n")
            failed = sum(1 for c in body["checks"] if c["r"] == "FAIL")
            return self.answer(200, {"ok": True, "lab_found": True, "url": base + "/labs/x",
                                     "completed": body["kind"] == "grade" and failed == 0 and body["rc"] == 0})
        if self.path == "/api/public/oslab/revoke":
            STATE["revoked"] = True
            return self.answer(200, {"ok": True})
        self.answer(404, {"error": "not found"})


server = HTTPServer(("127.0.0.1", 0), Handler)
with open(sys.argv[1], "w") as handle:
    handle.write(str(server.server_port))
server.serve_forever()
