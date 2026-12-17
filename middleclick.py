"""Import MiddleClick gestures from another local Mac account and enable login."""
import argparse
import os
from pathlib import Path
import plistlib
import pwd
import re
import shlex
import subprocess
import tempfile

DOMAIN = "art.ginzburg.MiddleClick"
KEYS = ("minimumFingers", "fingers", "allowMoreFingers", "tapToClick",
        "maxTimeDelta", "maxDistanceDelta", "ignoredAppBundles")


def merge(current, source):
    updated = current.copy()
    for key in KEYS:
        if key in source:
            updated[key] = source[key]
        else:
            updated.pop(key, None)
    if "needClick" in source and "tapToClick" not in source:
        updated["tapToClick"] = not source["needClick"]
    return updated


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("account", help="source account short name")
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z_][a-zA-Z0-9._-]*", args.account):
        parser.error("Invalid short name")
    user = pwd.getpwnam(args.account)
    if user.pw_uid < 501 or os.getuid() in (0, user.pw_uid):
        parser.error("Run as the destination user and select another login account")
    app = Path("/Applications/MiddleClick.app")
    if not app.is_dir():
        parser.error("Install MiddleClick in /Applications first")
    agent = "local.MiddleClick"
    template = Path(__file__).resolve().parent / "LaunchAgents" / (agent + ".plist")
    dest = Path.home() / "Library/LaunchAgents" / template.name
    if dest.exists() and dest.read_bytes() != template.read_bytes():
        parser.error("Review conflicting login agent first")
    path = Path(user.pw_dir) / "Library/Preferences" / (DOMAIN + ".plist")
    try:
        raw = path.read_bytes()
    except PermissionError:
        # Only the read runs under the source identity. Never run this script as root.
        cmd = shlex.join(["/usr/bin/sudo", "-u", args.account, "/usr/bin/plutil",
                          "-convert", "xml1", "-o", "-", str(path)])
        raw = subprocess.check_output(["/usr/bin/osascript", "-e",
            'on run argv', '-e', 'do shell script (item 1 of argv) with prompt "Read MiddleClick preferences from the source account" with administrator privileges',
            '-e', 'end run', cmd])
    source = plistlib.loads(raw)
    if not isinstance(source, dict) or not source:
        parser.error("No MiddleClick preferences found")
    run = subprocess.run
    run(["/usr/bin/osascript", "-e", 'tell application id "art.ginzburg.MiddleClick" to quit'], check=True)
    export = ["/usr/bin/defaults", "export", DOMAIN, "-"]
    result = run(export, capture_output=True)
    if result.returncode and (Path.home() / "Library/Preferences" / (DOMAIN + ".plist")).exists():
        parser.error("Could not back up current preferences")
    current = plistlib.loads(result.stdout) if result.returncode == 0 else {}
    backup = Path(tempfile.mkdtemp(prefix="MiddleClick-")) / "before.plist"
    backup.write_bytes(plistlib.dumps(current))
    print("Private backup:", backup)
    updated = merge(current, source)
    run(["/usr/bin/defaults", "import", DOMAIN, "-"], input=plistlib.dumps(updated), check=True)
    saved = plistlib.loads(subprocess.check_output(export))
    if merge(saved, source) != saved:
        parser.error("Could not verify settings")
    dest.parent.mkdir(parents=True, exist_ok=True)
    if not dest.exists():
        dest.write_bytes(template.read_bytes())
    gui = "gui/" + str(os.getuid())
    check = ["/bin/launchctl", "print", gui + "/" + agent]
    if run(check, capture_output=True).returncode:
        run(["/bin/launchctl", "bootstrap", gui, str(dest)], check=True)
    run(check, stdout=subprocess.DEVNULL, check=True)
    run(["/usr/bin/open", "-g", str(app)], check=True)
    print("MiddleClick preferences verified and login agent registered.")


if __name__ == "__main__":
    main()
