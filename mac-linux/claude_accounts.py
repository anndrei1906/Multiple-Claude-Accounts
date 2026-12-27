#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
VAL Accounts
Switch between several Claude Desktop accounts on macOS and Linux.
Each extra account runs Claude Desktop with its own profile folder (--user-data-dir).

Created by Virtuos Art Lab SRL.
Unofficial tool, not affiliated with Anthropic. MIT License.
"""
import base64
import hashlib
import json
import locale
import math
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import threading
import time
import urllib.request

try:
    import tkinter as tk
    from tkinter import font as tkfont
except ImportError:  # pragma: no cover
    sys.stderr.write("tkinter is missing. Ubuntu/Debian: sudo apt install python3-tk\n"
                     "macOS (Homebrew Python): brew install python-tk\n")
    sys.exit(1)

# ---------------------------------------------------------------- version and signed updates
APP_VERSION = "1.5.2"
UPDATE_BASE = "https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main/release/"
UPDATE_PUBKEY_N = "roHMf05on69Ufnb1/c/6dXUzrSFsHfcOQUKgP8KPKCOMaTwCfNSA7ace1X85BBh6X0RzEkF1c/fLV12lUy9hyKJttB1qmkCtmozRRgxkLcX5iqVx/piHzTEJiry6hNe+z7OqmKdw3ayiepAm/WKymmEZXYT7o3087A93BOpTsopVde+/gx6jy1Mn+Gvw0ed/6Zv2fMP7rbctfDRQXhczsmveNEuj/gQDb1x4z8IT5QwQub6FXV6BMcqRWtWJzKqE9Q2OtNQY+CB9Hnr+wuN++0ByihxvfVLy5u6iVhyL7QyQI75hObmWJLjFl3fJkV6ALGwBM1U2eTj+xMzJbboSOk5MIFnQ9M+9HjNcSuWWtroVXo7BzxJEBIi3ctZUgWzc6locGpLwtmY51ndTUy5hO4zj4xPthLb/Y6JKSMNol3k8iKFJ2qpABvQqOAB9bM3tMV5pdtSbCKHjhXorLcmw80DlMO04bDyF+0CRkWGMTyM5VpwdEF4YI6BXaL6um3TP"
UPDATE_PUBKEY_E = "AQAB"

BRAND_PNG = ("iVBORw0KGgoAAAANSUhEUgAAABQAAAAUCAMAAAC6V+0/AAAC/VBMVEUAAAALQjwQh1IQl1FuulgNPjoRh2cLS0MOZU8Re2hIiEpqx2gMWU0Qd0YGfHoRhlUz2IZjpVILPToNVD4Temgzk2o3zIRYlU5WqlZNok97xlkNRDsPbWARdWUQiE0UlU0zakQyf1kyplguqlBazHVP14ZN5IwQaEIWh08YhFEZhWIZhGQWpFE0WFglWkA2bVs2dkQwhkku1YNSoU5UvFVT1YlC0INK04N/f39rrlN3ulZ0uVZpslVzt1ZyzG5mwWVn1nYLPTsLPjkRRj0ORD0NRDoMTzsZTEwRT0QPSEIXWT4ZWUwPWkAWYj0TYkQRYUESaFsUb2MXekYReEcQckEafG8VeGkXj1MVil4ehHAamFATl08TlVAfnU4A//8kSEgybUg8f0kie0Q2c0crjE82kVsilEw5kUsonk4ummQ/plEyoFAroE08tlU/v38yzH8rzH4szn8xzYA7z4UuzoA00YIw5o1VVVVFfkdCfEpMmUxalU1NlkpXnktNrVFKsFNfsFBasFBazXtfyW9YyHZfxm9MzHpY0XhL0odT7JFmmWZnpVBop1Fmu1VvtFt0tlR2v2Rsv2F1wWBpw2lhzoVm5oF//3+Rtm2A2mj//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACg2a+DAAAA/3RSTlMA+/b894j7/fr9/fr89AaN+vzv+I0JLPsH8f6H/tayzL0LG/vv9v+RQ9AoT/8OSg6wvIoj/xJWmAJcMliQwwyJ/mzdOmi/2Qp3g00Uh88aWaR7NofKJ2E3aRk5QIKsAQeJJmH/HQ54n6whSGbG/wRC0/Rdt8dv/wOH/wqHocaBN7jKHzBUkKb7YokFNsQPZ6YcwTJjFf8CB/8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACOdFLWAAABbUlEQVR4nD3K05YkQQAA0cjMclUX2px2j23P2rZt27atv90z+7DxeE+g60ug7/DtezMfef5mjPTQ0CV0Uyyj75iT0SbnGq0x//LNK2lWLRUr/jDgRO+Z//GSG2F4FVguEms54kTvPrvu09EwvD4BHFqZ2PCW+w/49Hue8VaYJs1GNlmxowwPT+W1uWevWuNcvEY72e2y8y48zk/zZaHxnddNYlvpkOokZ0eeMJ13vzHabCLboE2p2vkLj35p+dksLxYaSNnBLqXKPad5qGlTfHVdF2l0Tiyuqlarj8zwc1bTNGzb6KZLqv0cqOeyTGpRFGHbdqlKIFP7VP0cH3K5TCaDVSzaO+nq9ss95ax/Kuc4zh08z7JKKdit1F6ODw4OVCoVTNPzilv8PYYK+J8QpmltJmnIM6kTqWq1v7+3l3hcmN66HbYhpYzFrIQQ8ThCCHP1wZJh/NNFFAJdL6y55SeTySAItrWvLxR0Xf8LQ/s7r9aNCn8AAAAASUVORK5CYII=")
ICON_PNG = ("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")

IS_MAC = sys.platform == "darwin"
HOME = os.path.expanduser("~")
BASE = (os.path.join(HOME, "Library", "Application Support") if IS_MAC
        else os.environ.get("XDG_CONFIG_HOME") or os.path.join(HOME, ".config"))
CONFIG = os.path.join(BASE, "Claude-Accounts.json")
UPD_STATE = os.path.join(BASE, "Claude-Accounts-updates.json")
PROFILE_RE = re.compile(r"^Claude-(Cont\d+)$")


# ---------------------------------------------------------------- language
def _is_romanian():
    vals = [os.environ.get(k, "") for k in ("LC_ALL", "LC_MESSAGES", "LANG", "LANGUAGE")]
    try:
        vals.append(locale.getlocale()[0] or "")
    except Exception:
        pass
    if IS_MAC:
        try:
            out = subprocess.run(["defaults", "read", "-g", "AppleLanguages"],
                                 capture_output=True, text=True, timeout=2).stdout
            first = re.findall(r'"?([A-Za-z]{2})[-_A-Za-z]*"?', out)
            if first:
                vals.insert(0, first[0])
        except Exception:
            pass
    for v in vals:
        if v:
            return v.lower().startswith("ro")
    return False


RO = _is_romanian()
T = {
    "app": "VAL Accounts",
    "subtitle": "Alege contul în care vrei să lucrezi" if RO else "Pick the account you want to work in",
    "add": "+   Adaugă cont" if RO else "+   Add account",
    "main": "Cont principal" if RO else "Main account",
    "acc": "Cont" if RO else "Account",
    "main_tag": "profil principal" if RO else "main profile",
    "open": "Deschide" if RO else "Open",
    "switch": "Comută" if RO else "Switch",
    "on": "Deschis" if RO else "Running",
    "off": "Închis" if RO else "Not running",
    "add_email": "Adaugă email-ul" if RO else "Add the email",
    "not_signed": "Neconectat încă" if RO else "Not signed in yet",
    "other": "alt cont logat, verifică" if RO else "different account signed in, check",
    "edit": "Editează contul" if RO else "Edit account",
    "new": "Cont nou" if RO else "New account",
    "name_lbl": "Nume (ex.: Muncă, Personal)" if RO else "Name (e.g. Work, Personal)",
    "email_lbl": "Email-ul contului" if RO else "Account email",
    "cancel": "Anulează" if RO else "Cancel",
    "save": "Salvează" if RO else "Save",
    "no_claude": ("Nu am găsit aplicația Claude Desktop instalată." if RO
                  else "Claude Desktop does not seem to be installed."),
    "upd_avail": "Versiune nouă: %s" if RO else "New version: %s",
    "upd_btn": "Actualizează" if RO else "Update",
    "updating": "Se instalează" if RO else "Installing",
    "upd_fail": "Actualizarea a eșuat: %s" if RO else "Update failed: %s",
    "no_code": ("Claude Code nu e instalat. Vezi: https://code.claude.com/docs/en/setup" if RO
                else "Claude Code is not installed. See: https://code.claude.com/docs/en/setup"),
    "made_by": "Creat de Virtuos Art Lab" if RO else "Created by Virtuos Art Lab",
    "notify": "Anunță-mă când apare o versiune nouă" if RO else "Notify me about new versions",
    "toast": ("Deschide VAL Accounts pentru a actualiza." if RO else "Open VAL Accounts to update."),
    "on_title": "Notificările sunt active" if RO else "Notifications are on",
    "on_body": ("Vei fi anunțat aici când apare o versiune nouă. Le poți opri din panou." if RO
                else "You will be told here when a new version is available. You can turn this off in the panel."),
}

# ---------------------------------------------------------------- colors
BG = "#1E1D1C"
CARD = "#2A2927"
CARD_HOV = "#353431"
BORDER = "#3A3936"
TEXT = "#F5F4EE"
MUTED = "#9C9A92"
EMAIL = "#C9C7BF"
ACCENT = "#D97757"
ACCENT_HOV = "#E38A6C"
GREEN = "#4CC38A"
GREY = "#6B6A66"
AMBER = "#E0A84E"
VIOLET = "#7A6BE0"
LIGHT = "#F2B89E"
PALETTE = ["#D97757", "#6A9BD8", "#7DB87C", "#B98AD8", "#D8B25E", "#5EC4C4"]


def _rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def blend(c1, c2, a):
    """Mix color c2 over c1 with opacity a (Tk has no alpha)."""
    a = max(0.0, min(1.0, a))
    r1, g1, b1 = _rgb(c1)
    r2, g2, b2 = _rgb(c2)
    return "#%02x%02x%02x" % (round(r1 + (r2 - r1) * a), round(g1 + (g2 - g1) * a), round(b1 + (b2 - b1) * a))


# ---------------------------------------------------------------- Claude app
def find_mac_app():
    for p in ("/Applications/Claude.app", os.path.join(HOME, "Applications", "Claude.app")):
        if os.path.isdir(p):
            return p
    try:
        out = subprocess.run(["mdfind", "kMDItemCFBundleIdentifier == 'com.anthropic.claudefordesktop'"],
                             capture_output=True, text=True, timeout=3).stdout.strip().splitlines()
        if out:
            return out[0]
    except Exception:
        pass
    return None


def find_linux_exe():
    for n in ("claude-desktop", "claude-desktop-unofficial"):
        p = shutil.which(n)
        if p:
            return p
    for p in ("/usr/bin/claude-desktop", "/opt/Claude/claude-desktop", "/usr/lib/claude-desktop/claude-desktop"):
        if os.path.exists(p):
            return p
    return None


MAC_APP = find_mac_app() if IS_MAC else None
LINUX_EXE = None if IS_MAC else find_linux_exe()


def profile_dir(pid):
    return os.path.join(BASE, "Claude" if pid == "Main" else "Claude-" + pid)


def list_profiles():
    ids = []
    try:
        for name in os.listdir(BASE):
            m = PROFILE_RE.match(name)
            if m and os.path.isdir(os.path.join(BASE, name)):
                ids.append(m.group(1))
    except OSError:
        pass
    ids.sort(key=lambda s: int(re.sub(r"\D", "", s) or 0))
    return ["Main"] + ids


def running_profiles():
    try:
        cmd = ["ps", "-axo", "command="] if IS_MAC else ["ps", "-eo", "args="]
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout
    except Exception:
        return set()
    res = set()
    for line in out.splitlines():
        if "--type=" in line or "claude_accounts" in line:
            continue
        if IS_MAC:
            if "/Claude.app/Contents/MacOS/Claude" not in line:
                continue
        elif "claude-desktop" not in line.lower():
            continue
        m = re.search(r"Claude-(Cont\d+)", line)
        res.add(m.group(1) if m else "Main")
    return res


def account_uuid(pid):
    path = os.path.join(profile_dir(pid), "config.json")
    try:
        with open(path, encoding="utf-8") as f:
            t = f.read()
    except OSError:
        return ""
    for key in ("lastKnownAccountUuid", "accountUuid"):
        m = re.search(r'"%s"\s*:\s*"([0-9a-fA-F-]{36})"' % key, t)
        if m:
            return m.group(1)
    return ""


def launch(pid):
    """Open the account. If it is already running, Claude brings its window to the front."""
    args = []
    if pid != "Main":
        d = profile_dir(pid)
        os.makedirs(d, exist_ok=True)
        args = ["--user-data-dir=" + d]
    try:
        if IS_MAC:
            if not MAC_APP:
                return False
            cmd = ["open", "-a", MAC_APP] if not args else ["open", "-n", "-a", MAC_APP, "--args"] + args
        else:
            if not LINUX_EXE:
                return False
            cmd = [LINUX_EXE] + args
        subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        return True
    except Exception:
        return False


# ---------------------------------------------------------------- updates
_DIGEST_INFO_SHA256 = bytes.fromhex("3031300d060960864801650304020105000420")


def _vt(v):
    try:
        return tuple(int(x) for x in str(v).split("."))
    except ValueError:
        return (0,)


def fetch(url, timeout=10):
    url += ("&" if "?" in url else "?") + "t=%d" % int(time.time())
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "claude-accounts/" + APP_VERSION})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.read()
    except Exception:
        # Some Python builds on macOS have no CA certificates: fall back to the system curl.
        out = subprocess.run(["curl", "-fsSL", "--max-time", str(timeout), url], capture_output=True, timeout=timeout + 5)
        if out.returncode != 0:
            raise IOError("download failed")
        return out.stdout


def verify_signature(data, sig):
    """RSA PKCS#1 v1.5 with SHA-256, checked against the public key built into this file."""
    n = int.from_bytes(base64.b64decode(UPDATE_PUBKEY_N), "big")
    e = int.from_bytes(base64.b64decode(UPDATE_PUBKEY_E), "big")
    k = (n.bit_length() + 7) // 8
    if len(sig) != k or int.from_bytes(sig, "big") >= n:
        return False
    t = _DIGEST_INFO_SHA256 + hashlib.sha256(data).digest()
    expected = b"\x00\x01" + b"\xff" * (k - len(t) - 3) + b"\x00" + t
    got = pow(int.from_bytes(sig, "big"), e, n).to_bytes(k, "big")
    return hashlib.sha256(got).digest() == hashlib.sha256(expected).digest()


def check_update():
    """Returns the signed manifest if a newer version is published, else None."""
    if "OWNER/REPO" in UPDATE_BASE or UPDATE_PUBKEY_N == "PUBKEY_MODULUS":
        return None
    try:
        data = fetch(UPDATE_BASE + "version.json")
        sig = base64.b64decode(fetch(UPDATE_BASE + "version.json.sig").strip())
        if not verify_signature(data, sig):
            return None
        m = json.loads(data.decode("utf-8"))
        if m.get("app") != "claude-accounts" or "maclinux" not in m.get("files", {}):
            return None
        return m if _vt(m.get("version")) > _vt(APP_VERSION) else None
    except Exception:
        return None


def install_update(manifest):
    f = manifest["files"]["maclinux"]
    if not re.fullmatch(r"[A-Za-z0-9._-]+", f["file"]):
        raise ValueError("invalid file name")
    data = fetch(UPDATE_BASE + f["file"], timeout=30)
    if hashlib.sha256(data).hexdigest() != f["sha256"].lower():
        raise ValueError("SHA-256 mismatch")
    target = os.path.abspath(__file__)
    tmp = target + ".new"
    with open(tmp, "wb") as fh:
        fh.write(data)
    os.chmod(tmp, 0o755)
    try:
        shutil.copy2(target, target + ".bak")
    except OSError:
        pass
    os.replace(tmp, target)
    return target

# ---------------------------------------------------------------- update notifications (once a day)
REMIND_AFTER = 7 * 86400
MAC_LABEL = "io.github.claude-accounts.updates"
MAC_PLIST = os.path.join(HOME, "Library", "LaunchAgents", MAC_LABEL + ".plist")
CFG_HOME = os.environ.get("XDG_CONFIG_HOME") or os.path.join(HOME, ".config")
SYSTEMD_DIR = os.path.join(CFG_HOME, "systemd", "user")
UNIT = "claude-accounts-update"
AUTOSTART = os.path.join(CFG_HOME, "autostart", UNIT + ".desktop")


def load_upd_state():
    st = {"notify": True, "setup": 0, "lastVersion": "", "lastTime": 0}
    try:
        with open(UPD_STATE, encoding="utf-8") as f:
            st.update(json.load(f))
    except Exception:
        pass
    return st


def save_upd_state(st):
    try:
        os.makedirs(BASE, exist_ok=True)
        with open(UPD_STATE, "w", encoding="utf-8") as f:
            json.dump(st, f, indent=2)
    except OSError:
        pass


def notify(title, body):
    if IS_MAC:
        # Text is passed as arguments, never pasted into the script.
        cmd = ["osascript", "-e", "on run argv", "-e",
               "display notification (item 2 of argv) with title (item 1 of argv)", "-e", "end run", title, body]
    else:
        cmd = ["notify-send", "-a", T["app"], "-i", "claude-desktop", "--", title, body.replace("<", "&lt;")]
    return subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15).returncode == 0


def _notify_quiet(title, body):
    try:
        notify(title, body)
    except Exception:
        pass


def background_check():
    st = load_upd_state()
    if not st["notify"]:
        return
    m = check_update()
    if not m:
        return
    now = int(time.time())
    if st["lastVersion"] == m["version"] and now - int(st["lastTime"] or 0) < REMIND_AFTER:
        return
    notes = (m.get("notes") or {}).get("ro" if RO else "en") or ""
    if notify(T["upd_avail"] % m["version"], (notes + "\n" + T["toast"]).strip()):
        st["lastVersion"], st["lastTime"] = m["version"], now
        save_upd_state(st)


def _quiet(*cmd):
    try:
        return subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15).returncode == 0
    except Exception:
        return False


def _write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def _remove(path):
    try:
        os.remove(path)
    except OSError:
        pass


def enable_notifications():
    me, py = os.path.abspath(__file__), sys.executable
    if IS_MAC:
        import plistlib
        os.makedirs(os.path.dirname(MAC_PLIST), exist_ok=True)
        _quiet("launchctl", "unload", MAC_PLIST)
        with open(MAC_PLIST, "wb") as f:
            plistlib.dump({"Label": MAC_LABEL, "ProgramArguments": [py, me, "--check-update"],
                           "StartCalendarInterval": {"Hour": random.randint(10, 17), "Minute": random.randint(0, 59)},
                           "ProcessType": "Background"}, f)
        _quiet("launchctl", "load", MAC_PLIST)
        return
    q = '"%s" "%s" --check-update' % (py, me)
    _write(os.path.join(SYSTEMD_DIR, UNIT + ".service"),
           "[Unit]\nDescription=VAL Accounts: check for a signed new version\n\n"
           "[Service]\nType=oneshot\nExecStart=%s\n" % q.replace("%", "%%"))
    _write(os.path.join(SYSTEMD_DIR, UNIT + ".timer"),
           "[Unit]\nDescription=VAL Accounts: daily update check\n\n"
           "[Timer]\nOnCalendar=*-*-* 10:00:00\nRandomizedDelaySec=8h\nPersistent=true\n\n"
           "[Install]\nWantedBy=timers.target\n")
    if _quiet("systemctl", "--user", "daemon-reload") and _quiet("systemctl", "--user", "enable", "--now", UNIT + ".timer"):
        _remove(AUTOSTART)
    else:  # no systemd user session: check once at every login instead
        for ext in (".service", ".timer"):
            _remove(os.path.join(SYSTEMD_DIR, UNIT + ext))
        _write(AUTOSTART, "[Desktop Entry]\nType=Application\nName=VAL Accounts update check\n"
                          "Exec=%s\nNoDisplay=true\nX-GNOME-Autostart-Delay=60\n" % q)


def disable_notifications():
    if IS_MAC:
        _quiet("launchctl", "unload", MAC_PLIST)
        _remove(MAC_PLIST)
        return
    _quiet("systemctl", "--user", "disable", "--now", UNIT + ".timer")
    for ext in (".service", ".timer"):
        _remove(os.path.join(SYSTEMD_DIR, UNIT + ext))
    _remove(AUTOSTART)
    _quiet("systemctl", "--user", "daemon-reload")


# ---------------------------------------------------------------- Claude Code in a terminal
def code_dir(pid):
    return os.path.join(HOME, ".claude-" + pid.lower())


def terminal_script(pid):
    """Shell line that starts Claude Code with this account's own sign-in.
    CLAUDE_CONFIG_DIR is the way Anthropic documents for parallel accounts; the main account uses ~/.claude."""
    env = "" if pid == "Main" else "export CLAUDE_CONFIG_DIR=%s; " % shlex.quote(code_dir(pid))
    return ('export PATH="$HOME/.local/bin:$PATH"; ' + env +
            "if command -v claude >/dev/null 2>&1; then claude; else echo %s; fi" % shlex.quote(T["no_code"]))


def open_terminal(pid):
    if pid != "Main":
        os.makedirs(code_dir(pid), exist_ok=True)
    line = terminal_script(pid)
    if IS_MAC:
        cmd = ["osascript", "-e", "on run argv", "-e", 'tell application "Terminal"', "-e", "activate",
               "-e", "do script (item 1 of argv)", "-e", "end tell", "-e", "end run", line]
    else:
        shell = ["bash", "-ic", line + "; exec bash"]
        for name, sep in (("gnome-terminal", ["--"]), ("konsole", ["-e"]), ("xfce4-terminal", ["-x"]),
                          ("kitty", []), ("alacritty", ["-e"]), ("x-terminal-emulator", ["-e"]), ("xterm", ["-e"])):
            if shutil.which(name):
                cmd = [name] + sep + shell
                break
        else:
            return False
    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, cwd=HOME, start_new_session=True)
    return True


# ---------------------------------------------------------------- data
def load_accounts():
    try:
        with open(CONFIG, encoding="utf-8") as f:
            data = json.load(f)
        return {k: {"name": v.get("name", ""), "email": v.get("email", ""), "uuid": v.get("uuid", "")}
                for k, v in data.get("accounts", {}).items()}
    except Exception:
        return {}


def save_accounts(acc):
    try:
        os.makedirs(BASE, exist_ok=True)
        with open(CONFIG, "w", encoding="utf-8") as f:
            json.dump({"accounts": acc}, f, ensure_ascii=False, indent=2)
    except OSError:
        pass


# ---------------------------------------------------------------- UI
def pick_font():
    fams = set(tkfont.families())
    for f in ("SF Pro Text", "Helvetica Neue", "Inter", "Ubuntu", "Cantarell", "Noto Sans", "DejaVu Sans"):
        if f in fams:
            return f
    return tkfont.nametofont("TkDefaultFont").actual()["family"]


def round_rect(cv, x1, y1, x2, y2, r, **kw):
    pts = [x1 + r, y1, x2 - r, y1, x2, y1, x2, y1 + r, x2, y2 - r, x2, y2,
           x2 - r, y2, x1 + r, y2, x1, y2, x1, y2 - r, x1, y1 + r, x1, y1]
    return cv.create_polygon(pts, smooth=True, **kw)


class Particle:
    __slots__ = ("x", "y", "vx", "vy", "r", "ph", "core")


class App:
    W = 456
    PAD = 18
    HEAD = 70
    CARD_H = 78
    GAP = 10
    ADD_H = 44
    BAR_H = 74

    def __init__(self):
        self.root = tk.Tk(className="claude-accounts")
        self.root.title(T["app"])
        self.root.configure(bg=BG)
        self.root.resizable(False, False)
        self.family = pick_font()
        self.f_title = (self.family, 18, "bold")
        self.f_sub = (self.family, 11)
        self.f_name = (self.family, 13, "bold")
        self.f_small = (self.family, 11)
        self.f_btn = (self.family, 12, "bold")
        self.accounts = load_accounts()
        self.cards = {}
        self.update = None
        self._upd_result = None
        self.upd_state = load_upd_state()
        self.t = 0.0
        self.cv = tk.Canvas(self.root, width=self.W, height=300, bg=BG, highlightthickness=0, bd=0)
        self.cv.pack()
        self._set_icon()
        self.build()
        self._init_fx()
        self.root.bind("<Escape>", lambda e: self.root.destroy())
        for n in range(1, 10):  # 1-9 open an account, Ctrl+1-9 open it in a terminal
            self.root.bind("<Key-%d>" % n, lambda e, k=n: self._key(k, False))
            self.root.bind("<Control-Key-%d>" % n, lambda e, k=n: self._key(k, True))
        self.root.after(33, self.animate)
        self.root.after(3000, self.refresh_loop)
        threading.Thread(target=lambda: setattr(self, "_upd_result", ("done", check_update())), daemon=True).start()
        self.root.after(500, self._poll_update)
        if self.upd_state["notify"] and int(self.upd_state["setup"]) < 1:
            self.root.after(1500, lambda: self._set_notify(True))

    def _set_icon(self):
        try:
            self._icon = tk.PhotoImage(data=ICON_PNG)
            self.root.iconphoto(True, self._icon)
        except tk.TclError:
            pass

    def _key(self, n, terminal):
        if self.root.focus_get() is not None and self.root.focus_get().winfo_toplevel() is not self.root:
            return  # typing in a dialog
        ids = list_profiles()
        if n <= len(ids):
            (open_terminal if terminal else self.open)(ids[n - 1])

    def fit(self, text, font, width):
        f = tkfont.Font(font=font)
        if f.measure(text) <= width:
            return text
        while text and f.measure(text + "...") > width:
            text = text[:-1]
        return text + "..."

    def acc(self, pid):
        return self.accounts.setdefault(pid, {"name": "", "email": "", "uuid": ""})

    def display_name(self, pid):
        a = self.acc(pid)
        if a["name"]:
            return a["name"]
        return T["main"] if pid == "Main" else re.sub(r"^Cont", T["acc"] + " ", pid)

    # ------------------------------------------------ layout
    def build(self):
        cv = self.cv
        cv.delete("ui")
        self.cards = {}
        ids = list_profiles()
        bar = (self.BAR_H + self.GAP) if self.update else 0
        self.H = self.PAD + self.HEAD + bar + len(ids) * (self.CARD_H + self.GAP) + self.ADD_H + self.PAD + 42
        cv.configure(height=self.H)
        P, W = self.PAD, self.W
        cv.create_text(P, P + 4, text=T["app"], fill=TEXT, font=self.f_title, anchor="nw", tags="ui")
        found = MAC_APP if IS_MAC else LINUX_EXE
        cv.create_text(P, P + 36, text=T["subtitle"] if found else T["no_claude"], fill=MUTED if found else AMBER,
                       font=self.f_sub, anchor="nw", tags="ui")
        y = P + self.HEAD
        if self.update:
            self._update_bar(y)
            y += self.BAR_H + self.GAP
        for i, pid in enumerate(ids):
            self._card(pid, i, y)
            y += self.CARD_H + self.GAP
        tag = "addbtn"
        bg = round_rect(cv, P, y, W - P, y + self.ADD_H, 10, fill=CARD, outline=BORDER, tags=("ui", tag))
        cv.create_text(W / 2, y + self.ADD_H / 2, text=T["add"], fill=TEXT, font=self.f_small, tags=("ui", tag))
        cv.tag_bind(tag, "<Enter>", lambda e: (cv.itemconfig(bg, fill=CARD_HOV), cv.configure(cursor="hand2")))
        cv.tag_bind(tag, "<Leave>", lambda e: (cv.itemconfig(bg, fill=CARD), cv.configure(cursor="")))
        cv.tag_bind(tag, "<ButtonRelease-1>", lambda e: self.add_account())
        ny, on = y + self.ADD_H + 10, bool(self.upd_state["notify"])
        cv.create_rectangle(P + 2, ny + 1, P + 13, ny + 12, fill=ACCENT if on else CARD, outline=ACCENT if on else GREY,
                            tags=("ui", "notifybox"))
        if on:
            cv.create_line(P + 4, ny + 7, P + 7, ny + 10, P + 11, ny + 4, fill="white", width=2, tags=("ui", "notifybox"))
        cv.create_text(P + 20, ny, text=T["notify"], fill=MUTED, font=(self.family, 9), anchor="nw",
                       tags=("ui", "notifybox"))
        cv.tag_bind("notifybox", "<Enter>", lambda e: cv.configure(cursor="hand2"))
        cv.tag_bind("notifybox", "<Leave>", lambda e: cv.configure(cursor=""))
        cv.tag_bind("notifybox", "<ButtonRelease-1>", lambda e: self._set_notify(not self.upd_state["notify"]))
        cv.create_text(W - P - 2, y + self.ADD_H + 10, text="v" + APP_VERSION, fill=GREY,
                       font=(self.family, 9), anchor="ne", tags="ui")
        by = ny + 32
        tid = cv.create_text(W / 2 + 12, by, text=T["made_by"], fill=MUTED, font=(self.family, 9), tags="ui")
        try:
            if not hasattr(self, "_brand"):
                self._brand = tk.PhotoImage(data=BRAND_PNG)
            cv.create_image(cv.bbox(tid)[0] - 15, by, image=self._brand, tags="ui")
        except tk.TclError:
            pass  # very old Tk without PNG support: text only
        self.update_status()

    def _set_notify(self, on):
        try:
            if on:
                enable_notifications()
            else:
                disable_notifications()
        except Exception as ex:
            sys.stderr.write("notifications: %s\n" % ex)
            return
        self.upd_state["notify"], self.upd_state["setup"] = on, 1 if on else 0
        save_upd_state(self.upd_state)
        self.build()
        if on:
            threading.Thread(target=lambda: _notify_quiet(T["on_title"], T["on_body"]), daemon=True).start()

    # ------------------------------------------------ update bar
    def _poll_update(self):
        if self._upd_result is None:
            self.root.after(500, self._poll_update)
            return
        if self._upd_result[1]:
            self.update = self._upd_result[1]
            self.build()

    def _update_bar(self, y):
        cv, P, W = self.cv, self.PAD, self.W
        m = self.update
        round_rect(cv, P, y, W - P, y + self.BAR_H, 12, fill="#382A23", outline=blend(BG, ACCENT, 0.55), tags="ui")
        cy = y + self.BAR_H / 2
        ix = P + 34
        cv.create_oval(ix - 20, cy - 20, ix + 20, cy + 20, fill=blend("#382A23", ACCENT, 0.25), outline="", tags="ui")
        for pts in ((ix, cy - 8, ix, cy + 4), (ix - 5, cy - 1, ix, cy + 4, ix + 5, cy - 1), (ix - 7, cy + 9, ix + 7, cy + 9)):
            cv.create_line(*pts, fill=LIGHT, width=2, capstyle="round", tags="ui")
        bx2 = W - P - 12
        bx1 = bx2 - max(96, tkfont.Font(font=self.f_btn).measure(T["upd_btn"]) + 26)
        tx, room = P + 66, bx1 - 12 - (P + 66)
        notes = (m.get("notes") or {}).get("ro" if RO else "en") or ""
        small = (self.family, 10)
        two = tkfont.Font(font=small).measure(notes) > room  # notes need a second line
        self.upd_text = cv.create_text(tx, cy - (0 if not notes else 18 if two else 10), text=self.fit(T["upd_avail"] % m["version"], self.f_name, room),
                                       fill=TEXT, font=self.f_name, anchor="w", tags="ui")
        if notes:
            cv.create_text(tx, cy + (12 if two else 11), text=self.fit(notes, small, room * 1.8), fill=EMAIL, font=small,
                           anchor="w", width=room, tags="ui")
        btag = "updbtn"
        b = round_rect(cv, bx1, cy - 16, bx2, cy + 16, 9, fill=ACCENT, outline="", tags=("ui", btag))
        self.upd_btn_text = cv.create_text((bx1 + bx2) / 2, cy, text=T["upd_btn"], fill="white", font=self.f_btn,
                                           tags=("ui", btag))
        cv.tag_bind(btag, "<Enter>", lambda e: (cv.itemconfig(b, fill=ACCENT_HOV), cv.configure(cursor="hand2")))
        cv.tag_bind(btag, "<Leave>", lambda e: (cv.itemconfig(b, fill=ACCENT), cv.configure(cursor="")))
        cv.tag_bind(btag, "<ButtonRelease-1>", lambda e: self._do_update())

    def _do_update(self):
        if getattr(self, "_updating", False):
            return
        self._updating = True
        self.cv.itemconfig(self.upd_btn_text, text=T["updating"])
        self.root.update_idletasks()
        try:
            target = install_update(self.update)
        except Exception as ex:
            self._updating = False
            self.cv.itemconfig(self.upd_text, text=T["upd_fail"] % ex)
            self.cv.itemconfig(self.upd_btn_text, text=T["upd_btn"])
            return
        self.root.destroy()
        os.execv(sys.executable, [sys.executable, target])

    def _card(self, pid, i, y):
        cv, P, W, H = self.cv, self.PAD, self.W, self.CARD_H
        tag = "card_" + pid
        bg = round_rect(cv, P, y, W - P, y + H, 12, fill=CARD, outline=BORDER, tags=("ui", tag))
        name = self.display_name(pid)
        cx, cy = P + 34, y + H / 2
        cv.create_oval(cx - 20, cy - 20, cx + 20, cy + 20, fill=PALETTE[i % len(PALETTE)], outline="", tags=("ui", tag))
        cv.create_text(cx, cy, text=name[:1].upper(), fill="white", font=(self.family, 15, "bold"), tags=("ui", tag))
        tx = P + 66
        cv.create_text(tx, y + 14, text=self.fit(name, self.f_name, W - P - 186 - tx), fill=TEXT, font=self.f_name, anchor="nw",
                       tags=("ui", tag))
        em = cv.create_text(tx, y + 35, text="", fill=EMAIL, font=self.f_small, anchor="nw", tags=("ui", tag))
        dot = cv.create_oval(tx, y + 58, tx + 7, y + 65, fill=GREY, outline="", tags=("ui", tag))
        st = cv.create_text(tx + 13, y + 61, text="", fill=MUTED, font=(self.family, 10), anchor="w", tags=("ui", tag))
        # go button
        btag = "go_" + pid
        bx2, bx1 = W - P - 12, W - P - 108
        gob = round_rect(cv, bx1, cy - 16, bx2, cy + 16, 9, fill=ACCENT, outline="", tags=("ui", btag))
        got = cv.create_text((bx1 + bx2) / 2, cy, text="", fill="white", font=self.f_btn, tags=("ui", btag))
        # edit (pencil)
        etag = "ed_" + pid
        ex = bx1 - 22
        cv.create_text(ex, cy, text="✎", fill=MUTED, font=(self.family, 15), tags=("ui", etag))

        # terminal (Claude Code)
        ttag, tm = "tm_" + pid, ex - 34
        round_rect(cv, tm - 11, cy - 9, tm + 11, cy + 9, 4, fill=CARD, outline=MUTED, tags=("ui", ttag))
        cv.create_line(tm - 6, cy - 4, tm - 2, cy, tm - 6, cy + 4, fill=MUTED, width=1.5, tags=("ui", ttag))
        cv.create_line(tm + 1, cy + 4, tm + 6, cy + 4, fill=MUTED, width=1.5, tags=("ui", ttag))

        def hover(on):
            cv.itemconfig(bg, fill=CARD_HOV if on else CARD)
            cv.configure(cursor="hand2" if on else "")

        for t_ in (tag, btag, etag, ttag):
            cv.tag_bind(t_, "<Enter>", lambda e: hover(True))
            cv.tag_bind(t_, "<Leave>", lambda e: hover(False))
        cv.tag_bind(btag, "<Enter>", lambda e: (hover(True), cv.itemconfig(gob, fill=ACCENT_HOV)), add="+")
        cv.tag_bind(btag, "<Leave>", lambda e: cv.itemconfig(gob, fill=ACCENT), add="+")
        cv.tag_bind(tag, "<ButtonRelease-1>", lambda e: self.open(pid))
        cv.tag_bind(btag, "<ButtonRelease-1>", lambda e: self.open(pid))
        cv.tag_bind(ttag, "<ButtonRelease-1>", lambda e: open_terminal(pid))
        cv.tag_bind(etag, "<ButtonRelease-1>", lambda e: self.edit(pid, T["edit"]))
        self.cards[pid] = {"em": em, "dot": dot, "st": st, "go": got}

    # ------------------------------------------------ status
    def update_status(self):
        run = running_profiles()
        changed = False
        for pid, c in self.cards.items():
            on = pid in run
            tag = T["main_tag"] if pid == "Main" else pid
            self.cv.itemconfig(c["dot"], fill=GREEN if on else GREY)
            self.cv.itemconfig(c["st"], text="%s  ·  %s" % (T["on"] if on else T["off"], tag))
            self.cv.itemconfig(c["go"], text=T["switch"] if on else T["open"])
            a = self.acc(pid)
            cur = account_uuid(pid)
            if not a["email"]:
                txt = T["add_email"] if (cur or pid == "Main") else T["not_signed"]
                self.cv.itemconfig(c["em"], text=txt, fill=GREY, font=(self.family, 11, "italic"))
                continue
            if not a["uuid"] and cur:
                a["uuid"] = cur
                changed = True
            if a["uuid"] and cur and a["uuid"] != cur:
                self.cv.itemconfig(c["em"], text=self.fit("%s  ·  %s" % (a["email"], T["other"]), self.f_small, 172), fill=AMBER, font=self.f_small)
            else:
                self.cv.itemconfig(c["em"], text=self.fit(a["email"], self.f_small, 172), fill=EMAIL, font=self.f_small)
        if changed:
            save_accounts(self.accounts)

    def refresh_loop(self):
        if len(list_profiles()) != len(self.cards):
            self.build()
        else:
            self.update_status()
        self.root.after(3000, self.refresh_loop)

    def open(self, pid):
        launch(pid)
        self.root.after(1500, self.update_status)

    # ------------------------------------------------ dialogs
    def edit(self, pid, title):
        res = self.dialog(title, self.display_name(pid), self.acc(pid)["email"])
        if not res:
            return False
        a = self.acc(pid)
        a["name"], a["email"], a["uuid"] = res[0], res[1], account_uuid(pid)
        save_accounts(self.accounts)
        self.build()
        return True

    def add_account(self):
        k = 2
        while os.path.exists(profile_dir("Cont%d" % k)):
            k += 1
        pid = "Cont%d" % k
        self.acc(pid)
        res = self.dialog(T["new"], "%s %d" % (T["acc"], k), "")
        if not res:
            self.accounts.pop(pid, None)
            return
        os.makedirs(profile_dir(pid), exist_ok=True)
        self.accounts[pid] = {"name": res[0], "email": res[1], "uuid": ""}
        save_accounts(self.accounts)
        self.build()
        self.open(pid)

    def dialog(self, title, name, email):
        d = tk.Toplevel(self.root, bg=BG)
        d.title(title)
        d.resizable(False, False)
        d.transient(self.root)
        fr = tk.Frame(d, bg=BG, padx=22, pady=18)
        fr.pack(fill="both", expand=True)
        tk.Label(fr, text=title, bg=BG, fg=TEXT, font=(self.family, 15, "bold")).pack(anchor="w", pady=(0, 12))
        entries = []
        for lbl, val in ((T["name_lbl"], name), (T["email_lbl"], email)):
            tk.Label(fr, text=lbl, bg=BG, fg=MUTED, font=self.f_small).pack(anchor="w", pady=(6, 3))
            e = tk.Entry(fr, width=34, bg="#141413", fg=TEXT, insertbackground=TEXT, relief="flat",
                         highlightthickness=1, highlightbackground=BORDER, highlightcolor=ACCENT,
                         font=(self.family, 13))
            e.insert(0, val)
            e.pack(fill="x", ipady=6)
            entries.append(e)
        result = {}

        def ok(_=None):
            n = entries[0].get().strip()
            if not n:
                entries[0].focus_set()
                return
            result["v"] = (n, entries[1].get().strip())
            d.destroy()

        btns = tk.Frame(fr, bg=BG)
        btns.pack(anchor="e", pady=(16, 0))
        for text, bgc, cmd in ((T["cancel"], CARD_HOV, d.destroy), (T["save"], ACCENT, ok)):
            b = tk.Label(btns, text=text, bg=bgc, fg="white" if bgc == ACCENT else TEXT,
                         font=self.f_btn if bgc == ACCENT else self.f_small, padx=16, pady=7, cursor="hand2")
            b.pack(side="left", padx=(8, 0))
            b.bind("<ButtonRelease-1>", lambda e, c=cmd: c())
        d.bind("<Return>", ok)
        d.bind("<Escape>", lambda e: d.destroy())
        d.update_idletasks()
        x = self.root.winfo_rootx() + (self.root.winfo_width() - d.winfo_width()) // 2
        y = self.root.winfo_rooty() + 60
        d.geometry("+%d+%d" % (max(x, 0), max(y, 0)))
        entries[0].focus_set()
        entries[0].select_range(0, "end")
        try:
            d.grab_set()
        except tk.TclError:
            pass
        self.root.wait_window(d)
        return result.get("v")

    # ------------------------------------------------ animated background
    def _glow(self, color, radius, alpha, rings=32):
        items = []
        for k in range(rings):
            f = (k + 1) / rings
            r = radius * (1 - k / rings)
            col = blend(BG, color, alpha * (f ** 1.6))
            items.append((self.cv.create_oval(0, 0, 0, 0, fill=col, outline="", tags="fx"), r))
        return {"items": items, "color": color, "radius": radius, "alpha": alpha, "x": 0.0, "y": 0.0}

    def bg_at(self, x, y):
        """Color of the animated aura at a point, so lines and particles blend in instead of looking dark."""
        col = BG
        for g in (self.aura1, self.aura2):
            d = math.hypot(x - g["x"], y - g["y"])
            if d < g["radius"]:
                f = 1 - d / g["radius"]
                col = blend(BG, g["color"], g["alpha"] * (f ** 1.6))
        return col

    def _place(self, g, x, y):
        g["x"], g["y"] = x, y
        for it, r in g["items"]:
            self.cv.coords(it, x - r, y - r, x + r, y + r)

    def _init_fx(self):
        cv, W = self.cv, self.W
        self.aura1 = self._glow(ACCENT, W * 0.55, 0.32)
        self.aura2 = self._glow(VIOLET, W * 0.50, 0.22)
        self.ring = cv.create_oval(0, 0, 0, 0, outline=BORDER, tags="fx")
        self.nodes = [(cv.create_oval(0, 0, 0, 0, outline="", tags="fx"), c) for c in (PALETTE[1], ACCENT)]
        self.lines = [cv.create_line(0, 0, 0, 0, fill=BG, width=1, state="hidden", tags="fx") for _ in range(90)]
        self.parts = []
        for _ in range(24):
            p = Particle()
            p.x, p.y = random.uniform(0, W), random.uniform(0, 600)
            p.vx, p.vy = random.uniform(-8, 8), random.uniform(-8, 8)
            p.r, p.ph = random.uniform(1.0, 2.4), random.uniform(0, 6.283)
            p.core = cv.create_oval(0, 0, 0, 0, fill=LIGHT, outline="", tags="fx")
            self.parts.append(p)
        cv.tag_lower("fx")

    def animate(self):
        dt = 0.033
        self.t += dt
        t, W, H, cv = self.t, self.W, self.H, self.cv
        self._place(self.aura1, W * (0.82 + 0.10 * math.sin(t * 0.21)), H * (0.10 + 0.07 * math.cos(t * 0.17)))
        self._place(self.aura2, W * (0.14 + 0.08 * math.cos(t * 0.15)), H * (0.92 + 0.05 * math.sin(t * 0.23)))
        # two accounts trading places on an orbit
        cx, cy, rx, ry = W - 66, 40, 30, 13
        base = self.bg_at(cx, cy)
        cv.coords(self.ring, cx - rx, cy - ry, cx + rx, cy + ry)
        cv.itemconfig(self.ring, outline=blend(base, "#FFFFFF", 0.18))
        for k, (node, color) in enumerate(self.nodes):
            a = t * 0.45 + k * math.pi
            depth = 0.5 + 0.5 * math.sin(a)
            x, y, r = cx + math.cos(a) * rx, cy + math.sin(a) * ry, 4.5 + 3.5 * depth
            cv.coords(node, x - r, y - r, x + r, y + r)
            cv.itemconfig(node, fill=blend(base, color, 0.5 + 0.4 * depth))
        for p in self.parts:
            p.x += p.vx * dt
            p.y += p.vy * dt
            if p.x < -10: p.x = W + 10
            elif p.x > W + 10: p.x = -10
            if p.y < -10: p.y = H + 10
            elif p.y > H + 10: p.y = -10
            f = 0.55 + 0.45 * math.sin(t * 2.0 + p.ph)
            cv.coords(p.core, p.x - p.r, p.y - p.r, p.x + p.r, p.y + p.r)
            cv.itemconfig(p.core, fill=blend(self.bg_at(p.x, p.y), LIGHT, 0.45 + 0.5 * f))
        n, D = 0, 105.0
        ps = self.parts
        for i in range(len(ps)):
            for j in range(i + 1, len(ps)):
                if n >= len(self.lines):
                    break
                dx, dy = ps[i].x - ps[j].x, ps[i].y - ps[j].y
                d = math.hypot(dx, dy)
                if d < D:
                    ln = self.lines[n]
                    cv.coords(ln, ps[i].x, ps[i].y, ps[j].x, ps[j].y)
                    mid = self.bg_at((ps[i].x + ps[j].x) / 2, (ps[i].y + ps[j].y) / 2)
                    cv.itemconfig(ln, fill=blend(mid, LIGHT, (1 - d / D) * 0.30), state="normal")
                    n += 1
        for ln in self.lines[n:]:
            cv.itemconfig(ln, state="hidden")
        self.root.after(33, self.animate)

    def run(self):
        self.root.update_idletasks()
        sw, sh = self.root.winfo_screenwidth(), self.root.winfo_screenheight()
        self.root.geometry("+%d+%d" % ((sw - self.W) // 2, max((sh - self.H) // 3, 20)))
        self.root.mainloop()


if __name__ == "__main__":
    if "--check-update" in sys.argv[1:]:
        try:
            background_check()
        except Exception as ex:
            sys.stderr.write("update check: %s\n" % ex)
    else:
        App().run()
