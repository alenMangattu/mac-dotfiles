"""Build a portable staging tree. Never writes to live settings."""
from pathlib import Path
import argparse, plistlib, shutil, subprocess
root = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("destination", type=Path, help="a new, empty staging directory")
parser.add_argument("--mouse-base", type=Path, help="optional clean Mac Mouse Fix 3.1 config v24")
args = parser.parse_args()
out = args.destination.expanduser().resolve()
cli = shutil.which("aerospace")
if not cli:
    parser.error("Install AeroSpace first and put its CLI on PATH.")
if any(ch in cli for ch in " \t\n$;&|"):
    parser.error("Use a standard Homebrew path for the AeroSpace CLI.")
if out.exists():
    parser.error("Choose a new directory to avoid overwriting existing files.")
out.mkdir(parents=True, mode=0o700)
config = out / ".config/aerospace"
shutil.copytree(root / ".config/aerospace", config)
for script in config.glob("*.sh"):
    script.write_text(script.read_text().replace("/opt/homebrew/bin/aerospace", cli))
    subprocess.run(["/bin/sh", "-n", script], check=True)
agents = out / "Library/LaunchAgents"
agents.mkdir(parents=True)
for path in (root / "LaunchAgents").glob("*.plist"):
    d = plistlib.loads(path.read_bytes())
    d["ProgramArguments"] = [s.replace("__HOME__",str(Path.home())) for s in d["ProgramArguments"]]
    (agents / path.name).write_bytes(plistlib.dumps(d))
bundle = out / "Applications/PointerPanels.app"
binary = bundle / "Contents/MacOS/PointerPanels"
binary.parent.mkdir(parents=True)
shutil.copyfile(root / "PointerPanels/Info.plist", bundle / "Contents/Info.plist")
subprocess.run(["swiftc","-O",str(root/"PointerPanels/PointerPanels.swift"),"-o",str(binary)],check=True)
subprocess.run(["codesign","--force","--sign","-",str(bundle)],check=True)
subprocess.run(["codesign","--verify",str(bundle)],check=True)
if args.mouse_base:
    base = plistlib.loads(args.mouse_base.expanduser().read_bytes())
    if base.get("Constants",{}).get("configVersion") != 24:
        parser.error("Mouse config version differs. Recreate mappings in the app instead.")
    settings = plistlib.loads((root / "preferences/mouse-fix.plist").read_bytes())
    for key, value in settings.items():
        if isinstance(value, dict):
            base.setdefault(key, {}).update(value)
        else:
            base[key] = value
    base.setdefault("State", {})["remapsAreInitialized"] = True
    mouse = out / "Library/Application Support/com.nuebling.mac-mouse-fix/config.plist"
    mouse.parent.mkdir(parents=True)
    mouse.write_bytes(plistlib.dumps(base))
print("Prepared",out,"for local use only. No live settings changed. Do not publish this directory.")
