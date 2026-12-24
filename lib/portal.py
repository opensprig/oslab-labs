#!/usr/bin/env python3
"""oslab's link to the OpenSprig learning portal. Run it through oslab, not directly.

  portal.py login [EMAIL]
                   link this workstation to the OpenSprig account with this email (that account approves
                   a code in the portal; no other account can)
  portal.py connect   let the lab pages run Start, Check, Finish, Verify and Check my lab on this workstation
                   (runs until stopped; `oslab connect` starts it in the background)
  portal.py status    show the account this workstation is linked to
  portal.py logout    unlink this workstation (the link is also removed in the portal)
  portal.py doctor --rc N --results FILE --started EPOCH
  portal.py report --kind grade|verify --lab LAB --rc N --results FILE --started EPOCH
                   [--steps FILE] [--os-release FILE]

Only the Python standard library is used, so it runs on the Python that RHEL 8, 9 and 10 ship
(3.6 or newer). The link is a token kept in ~/.config/oslab/token (mode 600). It can only send
lab results for its own account; it cannot read anything from the portal.

oslab connect only asks the portal for work (nothing connects in). The portal can only name a lab (or, for
doctor, a lab pack) and one of start, check, finish, verify or doctor; oslab then runs its own
`oslab start|grade|finish|verify <lab>` or `oslab doctor --check` from this copy of the labs. What that prints
is shown on this VM (`oslab watch`, and the log ~/.local/state/oslab/connect.log) and sent to the lab page as it
comes, so both show the same lines.
"""
import argparse
import fcntl
import glob
import json
import os
import platform
import re
import signal
import socket
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from collections import deque

VERSION = os.environ.get("OSLAB_VERSION", "dev")
PORTAL = os.environ.get("OSLAB_PORTAL_URL", "https://learning.opensprig.com").rstrip("/")
API = PORTAL + "/api/public/oslab"
CONFIG_DIR = os.environ.get("OSLAB_CONFIG_DIR") or os.path.join(os.path.expanduser("~"), ".config", "oslab")
TOKEN_FILE = os.path.join(CONFIG_DIR, "token")
MAX_CHECKS = 200
MAX_STEPS = 12
EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
LAB_RE = re.compile(r"^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$")
STEPS_RE = re.compile(r"^[a-z0-9_-]{1,40}( [a-z0-9_-]{1,40}){0,3}$")  # `task` ids of a check: the page steps it proves
# What the lab page may ask for, the oslab command it runs (without the lab), and how long that may take (seconds).
# verify runs a lab's solution: the portal offers it only to the lab's own team. doctor only checks (--check): fixes
# may need the student's password, which nobody can type in a background service.
ACTIONS = {
    "start": (["start"], 1800), "check": (["grade"], 900), "finish": (["finish"], 1800),
    "verify": (["verify"], 3600), "doctor": (["doctor", "--check"], 900),
}
# What this oslab tells the portal it can do (oslab-labs 2.0+). Old kits send nothing and only get start/check/finish.
CAPS = ["doctor", "verify", "live", "packs"]
PACK_RE = re.compile(r"^[a-z][a-z0-9-]{1,30}$")
STATE_DIR = os.environ.get("OSLAB_STATE_DIR") or os.path.join(os.path.expanduser("~"), ".local", "state", "oslab")
LOG_FILE = os.path.join(STATE_DIR, "connect.log")
LOG_MAX = 512 * 1024
LIVE_EVERY = 2.0


class PortalError(Exception):
    """The portal could not be reached, or answered with something that is not JSON."""


def call(method, path, body=None, token=None, timeout=20):
    data = None if body is None else json.dumps(body).encode("utf-8")
    req = urllib.request.Request(API + path, data=data, method=method)
    req.add_header("Accept", "application/json")
    req.add_header("User-Agent", "oslab/" + VERSION)
    if data is not None:
        req.add_header("Content-Type", "application/json")
    if token:
        req.add_header("Authorization", "Bearer " + token)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as res:
            return res.status, json.loads(res.read().decode("utf-8") or "{}")
    except urllib.error.HTTPError as err:
        try:
            payload = json.loads(err.read().decode("utf-8") or "{}")
        except ValueError:
            payload = {}
        return err.code, payload if isinstance(payload, dict) else {}
    except ValueError as err:
        raise PortalError("unexpected answer: %s" % err)
    except (urllib.error.URLError, socket.timeout, OSError) as err:
        raise PortalError(str(getattr(err, "reason", err)))


# ---- the link (token) --------------------------------------------------------------

def read_token():
    try:
        with open(TOKEN_FILE) as handle:
            return handle.read().strip() or None
    except OSError:
        return None


def save_token(token):
    os.makedirs(CONFIG_DIR, mode=0o700, exist_ok=True)
    tmp = TOKEN_FILE + ".tmp"
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as handle:
        handle.write(token + "\n")
    os.chmod(tmp, 0o600)
    os.replace(tmp, TOKEN_FILE)


def forget_token():
    try:
        os.remove(TOKEN_FILE)
    except OSError:
        pass


# ---- what is sent about this machine ----------------------------------------------

def os_release(path=None):
    info = {}
    try:
        with open(path or "/etc/os-release") as handle:
            for line in handle:
                if "=" in line:
                    key, value = line.rstrip("\n").split("=", 1)
                    info[key.strip()] = value.strip().strip('"').strip("'")
    except OSError:
        pass
    return {
        "id": info.get("ID", "")[:40],
        "version": info.get("VERSION_ID", "")[:20],
        "name": info.get("PRETTY_NAME", "")[:80],
    }


def repo_commit():
    """The commit of the lab repository in use, read from .git without needing the git command."""
    root = os.environ.get("OSLAB_ROOT", "")
    git = os.path.join(root, ".git")
    try:
        with open(os.path.join(git, "HEAD")) as handle:
            head = handle.read().strip()
        if not head.startswith("ref: "):
            return head[:12]
        ref = head[5:]
        loose = os.path.join(git, ref)
        if os.path.exists(loose):
            with open(loose) as handle:
                return handle.read().strip()[:12]
        with open(os.path.join(git, "packed-refs")) as handle:
            for line in handle:
                parts = line.split()
                if len(parts) == 2 and parts[1] == ref:
                    return parts[0][:12]
    except OSError:
        pass
    return ""


def client_info(os_path=None):
    return {
        "host": socket.gethostname()[:64],
        "os": os_release(os_path),
        "arch": platform.machine()[:20],
        "oslab": VERSION[:20],
        "commit": repo_commit(),
        "pack": active_pack(),
    }


def oslab_root():
    return os.environ.get("OSLAB_ROOT") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def known_packs():
    """The lab packs in this copy (packs/<id>/pack.json)."""
    out = []
    for path in sorted(glob.glob(os.path.join(oslab_root(), "packs", "*", "pack.json"))):
        name = os.path.basename(os.path.dirname(path))
        if PACK_RE.match(name):
            out.append(name)
    return out


def active_pack():
    """The pack this workstation's checks are for: OSLAB_PACK, else the one chosen at install, else rhcsa10."""
    pack = os.environ.get("OSLAB_PACK") or ""
    if not pack:
        try:
            with open(os.path.join(CONFIG_DIR, "pack")) as handle:
                pack = handle.read().strip()
        except OSError:
            pack = ""
    return pack if PACK_RE.match(pack or "") else "rhcsa10"


class Log(object):
    """The VM's record of what oslab connect ran (`oslab watch` follows it). Kept under LOG_MAX: the older half
    moves to connect.log.1. Never raises: a full disk must not stop a lab."""

    def __init__(self):
        self.ok = True
        try:
            os.makedirs(STATE_DIR, exist_ok=True)
        except OSError:
            self.ok = False

    def write(self, text):
        if not self.ok or not text:
            return
        try:
            if os.path.exists(LOG_FILE) and os.path.getsize(LOG_FILE) > LOG_MAX:
                os.replace(LOG_FILE, LOG_FILE + ".1")
            with open(LOG_FILE, "a", encoding="utf-8", errors="replace") as handle:
                handle.write(text)
        except OSError:
            pass


LOG = Log()


def say(text=""):
    """Prints a line here and writes it to the log, so `oslab watch` shows it too."""
    print(text)
    sys.stdout.flush()
    LOG.write(text + "\n")


# ---- commands ------------------------------------------------------------------------

def cannot_reach(err):
    print("oslab: cannot reach %s (%s). Check that this VM has internet access." % (PORTAL, err), file=sys.stderr)
    return 1


def printable(text):
    """Text the terminal can show: on a terminal without UTF-8, the dots of a hidden email become '*'."""
    encoding = getattr(sys.stdout, "encoding", None) or "ascii"
    try:
        text.encode(encoding)
        return text
    except (UnicodeEncodeError, LookupError):
        return text.replace(u"\u2022", "*").encode("ascii", "replace").decode("ascii")


def who(answer):
    """'Name (ab...@example.com)': the account a link belongs to, with most of its email hidden."""
    name = answer.get("name") or "your account"
    hint = answer.get("email_hint")
    return printable("%s (%s)" % (name, hint) if hint else name)


def ask_email(given):
    """The email of the account to link: from the command line, or asked for when oslab runs in a terminal."""
    email = (given or "").strip().lower()
    if not email:
        if not sys.stdin.isatty():
            print("Usage: oslab login EMAIL   (the email you sign in to OpenSprig with)", file=sys.stderr)
            return None
        try:
            email = input("Email you sign in to OpenSprig with: ").strip().lower()
        except (EOFError, KeyboardInterrupt):
            print()
            return None
    if len(email) > 254 or not EMAIL_RE.match(email):
        print("oslab: '%s' is not an email address. Run: oslab login you@example.com (the email you sign in to "
              "OpenSprig with)." % email[:80], file=sys.stderr)
        return None
    return email


def cmd_login(args):
    token = read_token()
    if token:
        try:
            status, me = call("GET", "/whoami", token=token)
        except PortalError as err:
            return cannot_reach(err)
        if status == 200:
            print("This workstation is already linked to %s. Run 'oslab logout' first to link another account."
                  % who(me))
            return 0
        forget_token()
    email = ask_email(getattr(args, "email", None))
    if not email:
        return 2
    try:
        status, start = call("POST", "/device", {"client": client_info(), "email": email})
    except PortalError as err:
        return cannot_reach(err)
    if status != 200 or "device_code" not in start:
        if status == 400 and start.get("error"):
            print("oslab: %s" % start["error"], file=sys.stderr)
        else:
            print("oslab: the portal did not start the link (%s). Try again in a minute."
                  % (start.get("error") or status), file=sys.stderr)
        return 1
    code = start["user_code"]
    expires = int(start.get("expires_in", 900))
    print()
    print("To link this workstation to the OpenSprig account %s:" % email)
    print("  1. Open %s" % start.get("verification_uri_complete", start.get("verification_uri", PORTAL + "/connect")))
    print("     (or go to %s and type the code %s)" % (start.get("verification_uri", PORTAL + "/connect"), code))
    print("  2. Sign in as %s, check that the page shows %s, and choose Link this machine." % (email, code))
    print("     Only that account can approve this code, and only once. Do not share the link.")
    print()
    print("Waiting for you to approve... (the code is valid for %d minutes; Ctrl+C stops)" % (expires // 60))
    interval = max(1, int(start.get("interval", 5)))
    deadline = time.time() + expires
    trouble = 0
    try:
        while time.time() < deadline:
            time.sleep(interval)
            try:
                status, answer = call("POST", "/token", {"device_code": start["device_code"]})
            except PortalError:
                trouble += 1
                if trouble >= 10:
                    print("oslab: lost contact with the portal. Run 'oslab login' again.", file=sys.stderr)
                    return 1
                continue
            state = answer.get("status")
            if state == "pending":
                continue
            if state == "slow_down":
                interval += 5
                continue
            if state == "approved" and answer.get("access_token"):
                save_token(answer["access_token"])
                print("Linked to %s. Results of 'oslab grade' now show on your lab pages." % who(answer))
                return 0
            if state == "denied":
                print("The link was cancelled in the portal. Nothing was saved.")
                return 1
            if state in ("expired", "used", "unknown"):
                break
            trouble += 1
            if trouble >= 10:
                break
    except KeyboardInterrupt:
        print()
        print("Stopped. Nothing was saved.")
        return 1
    print("The code expired before it was approved. Run 'oslab login %s' again." % email)
    return 1


def cmd_status(_args):
    token = read_token()
    if not token:
        print("Not linked. Run 'oslab login EMAIL' (the email you sign in to OpenSprig with) to see your results on "
              "your lab pages.")
        return 1
    try:
        status, me = call("GET", "/whoami", token=token)
    except PortalError as err:
        print("Linked, but the portal cannot be reached right now (%s)." % err)
        return 1
    if status == 200:
        print("Linked to %s on %s." % (who(me), PORTAL))
        if me.get("since"):
            print("Linked since %s." % str(me["since"])[:10])
        return 0
    if status == 401:
        forget_token()
        print("The link was removed in the portal. Run 'oslab login EMAIL' to link this workstation again.")
        return 1
    print("The portal answered %s. Try again later." % status)
    return 1


def cmd_logout(_args):
    token = read_token()
    if not token:
        print("This workstation is not linked.")
        return 0
    try:
        call("POST", "/revoke", {}, token=token)
    except PortalError:
        pass
    forget_token()
    print("This workstation is no longer linked. Results already sent stay in the portal.")
    return 0


# ---- oslab connect --------------------------------------------------------------------

def stamp():
    return time.strftime("%H:%M:%S")


def take_lock():
    """One oslab connect per workstation: a second one would run the same action twice."""
    os.makedirs(CONFIG_DIR, mode=0o700, exist_ok=True)
    fd = os.open(os.path.join(CONFIG_DIR, "connect.lock"), os.O_RDWR | os.O_CREAT, 0o600)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        os.close(fd)
        return None
    return fd


def lab_exists(lab):
    root = os.environ.get("OSLAB_ROOT", "")
    found = glob.glob(os.path.join(root, "session-*", "labs", lab)) + glob.glob(os.path.join(root, "packs", "*", "session-*", "labs", lab))
    return any(os.path.isdir(d) for d in found)


def run_action(action, token, live=True):
    """Runs the local oslab command for an action from the portal, showing its output here, in the log and (live)
    on the lab page. Returns (exit code, the last lines it printed). Anything but a known lab (or, for doctor, a
    known lab pack) and one of ACTIONS is refused."""
    kind, lab = action.get("kind"), str(action.get("lab") or "")
    if kind not in ACTIONS or not LAB_RE.match(lab):
        say("[%s] Refused a request this version of oslab does not know." % stamp())
        return 2, "oslab connect refused an unknown request."
    env = dict(os.environ)
    if kind == "doctor":
        # The "lab" of a doctor action is the lab pack to check.
        if lab not in known_packs() and lab != active_pack():
            msg = "The lab pack %s is not in your copy of the labs. Update them with: %s" % (lab, update_command())
            say("[%s] %s" % (stamp(), msg))
            return 127, msg
        env["OSLAB_PACK"] = lab
        args = []
    else:
        if not lab_exists(lab):
            msg = "The lab %s is not in your copy of the labs. Update them with: %s" % (lab, update_command())
            say("[%s] %s" % (stamp(), msg))
            return 127, msg
        args = [lab] + (["--yes"] if kind == "verify" else [])
    words, limit = ACTIONS[kind]
    say()
    say("[%s] From your lab page: oslab %s" % (stamp(), " ".join(words + args)))
    tail = deque(maxlen=20)
    stop = threading.Event()
    pending = []
    lock = threading.Lock()
    sending = {"on": bool(live)}

    def flush():
        with lock:
            chunk = "".join(pending)
            del pending[:]
        if not chunk or not sending["on"]:
            return
        try:
            status, _answer = call("POST", "/agent-progress", {"id": action.get("id"), "chunk": chunk[-8000:]}, token=token, timeout=10)
            if status == 404:
                sending["on"] = False  # an older portal: the output still arrives at the end
        except PortalError:
            pass

    def busy():
        # Every 2 s: send new output; every 15 s: tell the portal this workstation is still working on it.
        last_beat = time.time()
        while not stop.wait(LIVE_EVERY):
            flush()
            if time.time() - last_beat >= 15:
                last_beat = time.time()
                try:
                    call("POST", "/agent", {"busy": action.get("id"), "version": VERSION, "caps": CAPS}, token=token, timeout=10)
                except PortalError:
                    pass

    beat = threading.Thread(target=busy)
    beat.daemon = True
    beat.start()
    # Its own process group, so a time limit or a stop ends the whole command (ssh included), not only oslab.
    proc = subprocess.Popen([os.environ.get("OSLAB_BIN", "oslab")] + words + args, stdin=subprocess.DEVNULL,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, universal_newlines=True,
                            encoding="utf-8", errors="replace", start_new_session=True, env=env)

    def stop_group(sig):
        try:
            os.killpg(proc.pid, sig)
        except OSError:
            pass

    timer = threading.Timer(limit, stop_group, (signal.SIGKILL,))
    timer.daemon = True
    timer.start()
    try:
        for line in proc.stdout:
            sys.stdout.write(line)
            sys.stdout.flush()
            LOG.write(line)
            tail.append(line.rstrip("\n"))
            with lock:
                pending.append(line)
        rc = proc.wait()
    except KeyboardInterrupt:
        stop_group(signal.SIGINT)
        try:
            proc.wait(timeout=10)
        except subprocess.TimeoutExpired:
            stop_group(signal.SIGKILL)
        raise
    finally:
        timer.cancel()
        stop.set()
        flush()
    if rc < 0:
        rc = -1
        tail.append("Stopped after %d minutes." % (limit // 60))
    return rc, "\n".join(tail)


def update_command():
    return "curl -fsSL https://raw.githubusercontent.com/opensprig/oslab-labs/main/install.sh | bash"


def report_action(action, token, rc, output, started):
    body = {"id": action.get("id"), "rc": max(-1, min(255, rc)), "output": output[-2000:],
            "seconds": max(0, int(time.time() - started))}
    for _ in range(3):
        try:
            status, _answer = call("POST", "/agent-done", body, token=token, timeout=20)
            return status
        except PortalError:
            time.sleep(3)
    return 0


def cmd_connect(_args):
    token = read_token()
    if not token:
        print("This workstation is not linked yet. Run 'oslab login EMAIL' first.", file=sys.stderr)
        return 1
    if os.environ.get("OSLAB_SEND_RESULTS", "yes") != "yes":
        print("oslab: OSLAB_SEND_RESULTS is no, so Check on the lab page could not show your results. Remove that "
              "setting to use oslab connect.", file=sys.stderr)
        return 1
    if take_lock() is None:
        print("oslab connect is already running on this workstation, in another window.", file=sys.stderr)
        return 1
    try:
        status, me = call("GET", "/whoami", token=token)
    except PortalError as err:
        return cannot_reach(err)
    if status == 401:
        forget_token()
        print("The link was removed in the portal. Run 'oslab login EMAIL' to link this workstation again.")
        return 1
    if status != 200:
        print("The portal answered %s. Try again later." % status, file=sys.stderr)
        return 1
    say("[%s] Connected to %s as %s." % (stamp(), PORTAL, who(me)))
    say("Start, Check, Finish and Check my lab on your lab pages now run here; what they print shows here and on the page.")
    limit = int(os.environ.get("OSLAB_CONNECT_MAX_ACTIONS", "0") or 0)  # for the offline tests
    handled = 0
    trouble = 0
    action = None
    try:
        while True:
            try:
                status, answer = call("POST", "/agent", {"version": VERSION, "caps": CAPS}, token=token, timeout=20)
            except PortalError as err:
                trouble += 1
                if trouble == 1:
                    say("[%s] Lost contact with the portal (%s). Trying again..." % (stamp(), err))
                time.sleep(min(30, 5 * trouble))
                continue
            if trouble:
                say("[%s] Back in contact with the portal." % stamp())
                trouble = 0
            if status == 401:
                forget_token()
                print("The link was removed in the portal. Run 'oslab login EMAIL' to link this workstation again.")
                return 1
            if status == 404:
                print("The learning portal does not offer oslab connect yet. Type the oslab commands instead.",
                      file=sys.stderr)
                return 1
            if status != 200:
                time.sleep(15)
                continue
            action = answer.get("action")
            if action:
                started = time.time()
                rc, output = run_action(action, token)
                report_action(action, token, rc, output, started)
                say("[%s] %s" % (stamp(), "Done." if rc == 0 else "Finished with exit code %d." % rc))
                action = None
                handled += 1
                if limit and handled >= limit:
                    return 0
                continue
            time.sleep(max(1, min(60, int(answer.get("poll_after", 15)))))
    except KeyboardInterrupt:
        print()
        if action:
            report_action(action, token, 130, "Stopped on workstation (Ctrl+C).", time.time())
        say("[%s] Disconnected. Run 'oslab connect' again to use the buttons on your lab pages." % stamp())
        return 0


def read_results(path):
    checks = []
    try:
        with open(path, encoding="utf-8", errors="replace") as handle:
            for line in handle:
                parts = line.rstrip("\n").split("\t")
                if len(parts) < 2 or parts[0] not in ("PASS", "FAIL", "ERROR"):
                    continue
                check = {"r": parts[0], "t": parts[1].strip()[:300]}
                steps = " ".join(parts[2].split()) if len(parts) > 2 else ""
                if steps and STEPS_RE.match(steps):
                    check["k"] = steps
                checks.append(check)
    except OSError:
        pass
    return checks


def read_steps(path):
    steps = []
    try:
        with open(path, encoding="utf-8", errors="replace") as handle:
            for line in handle:
                parts = line.rstrip("\n").split("\t")
                if len(parts) < 3:
                    continue
                steps.append({
                    "step": parts[0][:20],
                    "result": parts[1] if parts[1] in ("ok", "fail", "skip") else "fail",
                    "seconds": int(parts[2]) if parts[2].isdigit() else 0,
                    "note": (parts[3] if len(parts) > 3 else "")[:300],
                })
    except OSError:
        pass
    return steps[:MAX_STEPS]


def cmd_report(args):
    token = read_token()
    if not token:
        return 0
    found = read_results(args.results) if args.results else []
    errors = [c["t"] for c in found if c["r"] == "ERROR"]
    checks = [c for c in found if c["r"] in ("PASS", "FAIL")][:MAX_CHECKS]
    error = errors[0] if errors else ""
    if not error and args.kind == "grade" and args.rc >= 2:
        error = "The grader stopped with an error (exit code %d)." % args.rc
    body = {
        "lab": args.lab,
        "kind": args.kind,
        "rc": args.rc,
        "checks": checks,
        "error": error[:500],
        "steps": read_steps(args.steps) if args.steps else [],
        "seconds": max(0, int(time.time()) - args.started) if args.started else 0,
        "client": client_info(args.os_release),
    }
    try:
        status, answer = call("POST", "/runs", body, token=token)
    except PortalError as err:
        print("oslab: could not send the results to the learning portal (%s)." % err, file=sys.stderr)
        return 0
    if status == 200:
        if answer.get("lab_found") is False:
            print("The learning portal has no lab called '%s' yet, so these results were not saved there." % args.lab)
        elif args.kind == "verify":
            print("Verification of %s sent to the learning portal." % args.lab)
        elif answer.get("url"):
            print("Results sent to your lab page: %s" % answer["url"])
        else:
            print("Results sent to the learning portal.")
        if answer.get("completed"):
            print("Lab complete. Well done!")
        return 0
    if status == 401:
        forget_token()
        print("oslab: this workstation is no longer linked. Run 'oslab login EMAIL' to link it again.", file=sys.stderr)
        return 0
    if status == 403:
        # The lab is not open to this account yet (for example before its session), as on the lab page.
        print("oslab: results not sent: %s" % (answer.get("error") or "this lab is not open for your account."),
              file=sys.stderr)
        if args.kind == "grade":
            print("       Run 'oslab grade %s' again once the lab is open on your lab page." % args.lab, file=sys.stderr)
        return 0
    if status == 429:
        print("oslab: too many results in a short time; this one was not sent.", file=sys.stderr)
        return 0
    print("oslab: the learning portal did not accept the results (%s)." % (answer.get("error") or status),
          file=sys.stderr)
    return 0


def cmd_doctor(args):
    """Sends the result of verify-env.sh (oslab doctor), so the dashboard shows Lab ready or what to fix."""
    token = read_token()
    if not token:
        return 0
    found = read_results(args.results) if args.results else []
    checks = [{"r": c["r"], "t": c["t"]} for c in found if c["r"] in ("PASS", "FAIL")][:100]
    body = {"rc": args.rc, "checks": checks, "seconds": max(0, int(time.time()) - args.started) if args.started else 0,
            "client": client_info()}
    try:
        status, answer = call("POST", "/doctor", body, token=token)
    except PortalError as err:
        print("oslab: could not send the check to the learning portal (%s)." % err, file=sys.stderr)
        return 0
    if status == 200:
        if answer.get("ok"):
            print("Sent to the learning portal: your dashboard now shows Lab ready.")
        else:
            print("Sent to the learning portal: your dashboard shows what to fix. Run 'oslab doctor' again after fixing it.")
        return 0
    if status == 401:
        forget_token()
        print("oslab: this workstation is no longer linked. Run 'oslab login EMAIL' to link it again.", file=sys.stderr)
        return 0
    if status == 404:
        print("oslab: the learning portal does not take lab checks yet.", file=sys.stderr)
        return 0
    print("oslab: the learning portal did not accept the check (%s)." % (answer.get("error") or status), file=sys.stderr)
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(prog="oslab-portal", description="oslab's link to the OpenSprig learning portal.")
    sub = parser.add_subparsers(dest="command")
    login = sub.add_parser("login")
    login.add_argument("email", nargs="?")
    sub.add_parser("status")
    sub.add_parser("connect")
    doc = sub.add_parser("doctor")
    doc.add_argument("--rc", type=int, default=1)
    doc.add_argument("--results")
    doc.add_argument("--started", type=int, default=0)
    sub.add_parser("logout")
    rep = sub.add_parser("report")
    rep.add_argument("--kind", choices=("grade", "verify"), required=True)
    rep.add_argument("--lab", required=True)
    rep.add_argument("--rc", type=int, default=0)
    rep.add_argument("--results")
    rep.add_argument("--steps")
    rep.add_argument("--started", type=int, default=0)
    rep.add_argument("--os-release", dest="os_release")
    args = parser.parse_args(argv)
    commands = {"login": cmd_login, "status": cmd_status, "logout": cmd_logout, "report": cmd_report,
                "connect": cmd_connect, "doctor": cmd_doctor}
    if args.command not in commands:
        parser.print_help()
        return 2
    return commands[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
