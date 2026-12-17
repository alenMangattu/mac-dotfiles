# MacBook window, keyboard and mouse setup

**One-file restore guide · 17 December 2026**
Give this entire README to an AI agent on a new Mac. Every source file is embedded below. The separate files in the repository are convenient for editing.

## Instructions for the agent

> Restore my two-display Mac workflow. Inspect the new Mac first and back up any settings you would replace. Use the actual keyboard devices, Homebrew path and display order. Preserve unrelated customizations. Keep workspace shortcuts on logical Option only. Brightness and new windows follow the pointer, while workspace shortcuts follow keyboard focus. Build PointerPanels locally and explain any macOS permission prompts. Test both screens, including Firefox’s actual profile picker. Report anything you could not verify. Keep generated files, personal settings and backups outside the repository.

## What should happen

The original arrangement has the built-in screen on the left and an external screen on the right. AeroSpace numbers displays by position. The setup supports two displays. Recheck the order with `aerospace list-monitors` after docking. The display numbers are independent of macOS’s choice of main screen.

| Logical keys | Result |
| --- | --- |
| Option + 1…9 | Select 1…9 on display 1, or 11…19 on display 2 |
| Option + 0 | Select 1 on display 1, or 10 on display 2 |
| Option + Shift + number | Send the window to the corresponding workspace on the focused display |
| Option + comma / period | Focus left / right display and bring the pointer over |
| Option + Shift + comma / period | Send the window to the visible workspace on the left / right display |
| Command + number | Leave available to apps |
| Option + J / K | Focus right / left with wrapping |
| Option + H / L | Grow / shrink the current tile |
| Option + Shift + J / K | Move left / down |
| Option + I / D | Join up / left |
| Option + Return / Shift + Option + Return | Swap with previous window / open Terminal |
| Option + T or Space / F / M | Cycle tile orientation / toggle floating / cycle accordion orientation |
| Option + Shift + F / Space | Toggle AeroSpace fullscreen / floating |
| Option + Q or Option + Shift + C | Close the focused window and quit the app if it was the last window (requires step 3a) |
| Option + P | Trigger Spotlight through System Events |
| Option + A / S | Lower / raise output volume by 7 |
| Option + Shift + X / S | Region / interactive screenshot in ~/Pictures/Screenshots |
| Option + Shift + R | Reload AeroSpace |
| F1 / F2 without Fn | Dim / brighten the display under the pointer |

The TOML contains a resize mode with no entry binding. Option + R is only a comment. No Alt-Tab remapper is included.

## Rebuild on a new Mac

1. **Install dependencies.** The source Mac ran AeroSpace 0.20.3-Beta, MonitorControl 4.4.0 and Mac Mouse Fix 3.1.0. Use compatible versions and verify syntax before reloading. Install Apple Command Line Tools for Swift and Python 3. With Homebrew available, the usual package commands are below. Check the [AeroSpace guide](https://nikitabobko.github.io/AeroSpace/guide), [MonitorControl](https://github.com/MonitorControl/MonitorControl) and [Mac Mouse Fix](https://macmousefix.com/) if package names change.

```sh
xcode-select -p || xcode-select --install
brew install --cask nikitabobko/tap/aerospace
brew install --cask monitorcontrol mac-mouse-fix
```

2. **Prepare a private staging folder.** If working from this file alone, save each appendix block under its heading, preserving the dot directories. Launch Mac Mouse Fix once, configure the buttons and quit it and its helper before importing settings. From the repository root, run the following. Omit the second line of the Python command and its preceding backslash to skip merging mouse settings. Use a fresh destination each time.

```sh
stage="$(mktemp -d)/staged"
python3 prepare.py "$stage" \
  --mouse-base "$HOME/Library/Application Support/com.nuebling.mac-mouse-fix/config.plist"
```

The script compiles and ad hoc signs the helper, adjusts paths and creates an optional mouse config. It never writes to the live settings. Keep the staging folder private because the new Mac's local paths and mouse app state are in it.

3. **Install selectively.** Mirror the staged paths under your home directory after reviewing differences and backing up conflicts. Check for an existing ~/.aerospace.toml or a custom XDG config root. Put all three AeroSpace files together in ~/.config/aerospace and create ~/Pictures/Screenshots. Place PointerPanels.app in ~/Applications. Place com.aerospace.plist in ~/Library/LaunchAgents. The optional MiddleClick importer installs its own agent. The AeroSpace agent expects /Applications/AeroSpace.app and restarts it if it exits. Use just one startup method per app. Skip the AeroSpace agent if using the app’s login option instead. Copy only the merged Mac Mouse Fix config into its corresponding Application Support directory.

**3a. Quit apps on the last window.** The repository and appendix use plain `close`. After copying the files, replace the two existing bindings under `[mode.main.binding]` in `~/.config/aerospace/aerospace.toml` with these lines. Repeat this step if you reinstall the stock config.

```toml
    alt-q = 'close --quit-if-last-window'
    alt-shift-c = 'close --quit-if-last-window'
```

Run the reload check in step 5. Test with two saved windows of the same app. The first shortcut press should close one window and the second should quit the app. The red close button keeps its usual behavior. To undo, change both commands back to `close` and reload.

4. **Start both helpers at login.** Open System Settings → General → Login Items & Extensions → Open at Login. Add ~/Applications/PointerPanels.app and /Applications/MonitorControl.app by name, or run the AppleScript below from the repository root. The script asks System Events to register missing entries. Skip the script if you added both manually. Keep MonitorControl’s separate login helper off to avoid duplicates.

**Upgrading an older setup?** If ~/Library/LaunchAgents/local.pointerpanels.agent.plist launches PointerPanels through /usr/bin/open, move that plist outside LaunchAgents as a backup before signing in again. macOS can block that generic entry under the name “open”. Leave unrelated entries alone.

5. **Activate.** Run the bootstrap line only for a fresh AeroSpace agent. Grant Accessibility in System Settings to AeroSpace, PointerPanels, MonitorControl and the Mac Mouse Fix helper as needed. Review additional Automation or screen capture prompts for Spotlight and screenshots. Permissions cannot be transferred from a previous Mac.

```sh
launchctl bootstrap "gui/$(id -u)" "$HOME/Library/LaunchAgents/com.aerospace.plist"
osascript login-items.applescript
open -g "$HOME/Applications/PointerPanels.app"
open -a MonitorControl
open -a "Mac Mouse Fix"
aerospace config --config-path
aerospace reload-config --dry-run --no-gui && aerospace reload-config --no-gui
aerospace list-monitors
aerospace list-workspaces --monitor all --visible
```

## Input preferences

- **Keyboard.** On both recorded Apple keyboard types, left and right Command and Option are swapped. Use [Modifier Keys](https://support.apple.com/en-me/guide/mac-help/-mchlp1011/mac) in System Settings → Keyboard → Keyboard Shortcuts for each corresponding keyboard. With the swap, the physical Command key sends Option. Test the labels before changing any shortcuts. Control stays Control. The [HID mappings](https://developer.apple.com/library/archive/technotes/tn2450/) in keyboard.plist use vendor and product codes, which vary by keyboard. Do not apply those device keys blindly. The old Karabiner profile had no remaps and is unnecessary.
- **Brightness.** In MonitorControl enable native Apple brightness keys. Select “Depends on mouse pointer position” for brightness and leave synchronization off. Keep standard function-key mode off. The two zeros in macOS.json describe the effective defaults. Let the app detect external DDC/CI support and use software dimming if necessary. No monitor identifiers or stored brightness values are included.
- **Mouse.** Enable Mac Mouse Fix at login. Scroll direction reversed, smoothing off, system speed, trackpad simulation off. Shift scrolls horizontally, Option enables precision, Control enables fast scrolling and Command zooms. Both side buttons click symbolic hotkey 32. Hold button 4 and drag for a three-finger swipe or scroll for a four-finger pinch. Hold button 5 and drag for a two-finger swipe or scroll to zoom. Pointer sensitivity is 1, acceleration 0.6875 and system acceleration is disabled in the app. The exported plist contains only preference sections. If the schema differs from version 24, recreate the settings in the app.
- **System settings.** macOS.json records selected mouse, trackpad, keyboard and menu bar preferences as a reference. Use the UI where possible. Trackpad tap-to-click is on and three-finger drag is off. AeroSpace uses the squares menu bar style. Avoid importing whole defaults domains.

## MiddleClick at login

Install [MiddleClick](https://github.com/artginzburg/MiddleClick) in /Applications and grant it Accessibility if prompted. This is separate from the Mac Mouse Fix side buttons.

To copy gestures between accounts on the same Mac, sign in to the destination account and run the following from the repository root. Replace SOURCE_ACCOUNT with the other account’s short name.

```sh
python3 middleclick.py SOURCE_ACCOUNT
```

The importer may request administrator approval to read the other account’s MiddleClick preferences. It backs up the destination preferences in a private temporary directory, copies gesture settings and ignored apps, then starts MiddleClick and registers its login agent. Missing gesture overrides revert to app defaults. When tap behavior follows macOS, check **Trackpad → Point & Click → Tap to click** on the destination Mac.

For a new Mac without the source account, use MiddleClick’s own launch-at-login option or copy `LaunchAgents/local.MiddleClick.plist` to `~/Library/LaunchAgents/` and sign in again. Use only one startup method. The agent opens the app once per login, so quitting it does not trigger a restart.

After signing in, run `pgrep -x MiddleClick` and try a middle click on a browser link. It should open a new tab. If the gesture also opens Look Up, check your three-finger trackpad settings.

## If the mouse side buttons stop working

On the Attack Shark, click either side button to open Mission Control. Hold button 4 and drag up for Mission Control or sideways to switch Spaces. Hold button 5 and drag to scroll or navigate.

If clicks and drags both fail, check **Mac Mouse Fix → General** and the helper’s Accessibility permission. The enable switch can appear on while the Buttons tab stays disabled. On one setup, starting the bundled helper directly restored both gestures without changing the mappings.

```sh
open -gj "/Applications/Mac Mouse Fix.app/Contents/Library/LoginItems/Mac Mouse Fix Helper.app"
```

Open **Buttons** and check the assignments for buttons 4 and 5. Test both gestures again after signing out and back in.

**Optional login fallback.** If the helper repeatedly fails to start at login, first check that macOS allows Mac Mouse Fix to run in the background. If manual launch works, a per-user LaunchAgent can wait 15 seconds after login, check for the running helper and open it only if missing. This fallback is local to the machine and still needs a fresh-login test. The repository does not install it.

## Window placement and checks

AeroSpace invokes window-at-pointer.sh for newly detected windows, including floating ones. It skips startup restoration. PointerPanels checks visible windows every quarter second for eligible standalone panels that AeroSpace can miss. It uses macOS Accessibility to move them to the center of the pointer’s display. The helper can also raise a standalone Firefox picker. A window may briefly appear on its original screen. Existing browser windows, tabs, attached sheets and app-specific focus behavior are separate cases. Native fullscreen Spaces can hide a correctly positioned panel. For that case, switch to a regular desktop or use AeroSpace fullscreen.

1. With workspace 3 visible on the left, focus the right display and press logical Option + 3. Expect 3 and 13. Try Option + 0 on the right and confirm the left stays on 3. Check logical Command + number inside a browser.
2. Send a test window across monitors, then within one monitor. Move the pointer without clicking and test F1 and F2 on each display. Test both side buttons and scroll modifiers.
3. On normal desktops, open a fresh window and then run `open -na Firefox --args -P` if Firefox is installed. Check the picker’s location and keyboard focus on both screens. Cancel without changing profiles. The original picker moved to the correct coordinates, but visibility over native fullscreen was not verified. Check ~/Library/Logs/PointerPanels.log for the last status.
4. After signing out and back in, check both apps appear once in Open at Login. Run `pgrep -x PointerPanels` and `pgrep -x MonitorControl`. Each should print one process ID. Repeat the placement and F1 tests. If an app runs but fails to respond, check Accessibility permissions.
5. To roll back, remove the two named login items, quit both helpers and restore your backups. If you installed the AeroSpace agent, run `launchctl bootout "gui/$(id -u)/com.aerospace"` and remove its plist. Revert modifier keys per keyboard and revoke unused Accessibility permissions.

## Source files

The appendix mirrors the repository. The helper is included as source. No app binaries, license data, personal home paths, display serials or permission databases are needed.

### `.config/aerospace/aerospace.toml`

```toml
# DWM-inspired AeroSpace configuration
# Modified: main mod key is Option/Alt instead of Command

# Enable normalizations for a cleaner tiling experience
enable-normalization-flatten-containers = true
enable-normalization-opposite-orientation-for-nested-containers = true

# Keep the pointer stationary when an app opens a window on another screen.
# Only route newly detected windows, never the existing session at login.
[[on-window-detected]]
    if.during-aerospace-startup = false
    run = 'exec-and-forget /bin/sh ~/.config/aerospace/window-at-pointer.sh'

[mode.main.binding]
    # Terminal (Alt+Shift+Enter in dwm style)
    alt-shift-enter = 'exec-and-forget open -na Terminal'

    # Swap focused window with master (Alt+Enter in dwm, aka zoom)
    alt-enter = 'swap dfs-prev'

    # Application launcher (Alt+p for Spotlight)
    alt-p = 'exec-and-forget osascript -e "tell application \"System Events\" to key code 49 using {command down}"'

    # Focus stack navigation with wrapping (Alt+j/k in dwm)
    alt-j = 'focus --boundaries-action wrap-around-the-workspace right'
    alt-k = 'focus --boundaries-action wrap-around-the-workspace left'

    # Window resizing (Alt+h/l in dwm)
    alt-h = 'resize smart +50'
    alt-l = 'resize smart -50'

    # Move windows (similar to dwm's Mod+Shift+j/k)
    alt-shift-j = 'move left'
    alt-shift-k = 'move down'

    # Join windows to create splits
    alt-i = 'join-with up'
    alt-d = 'join-with left'

    # Close window (Alt+Shift+c in dwm)
    alt-shift-c = 'close'

    # Fullscreen toggle (Alt+Shift+f)
    alt-shift-f = 'fullscreen'

    # Toggle floating (Alt+Shift+Space)
    alt-shift-space = 'layout floating tiling'

    # Layout switching (Alt+t/f/m)
    alt-t = 'layout tiles horizontal vertical'
    alt-f = 'layout floating tiling'
    alt-m = 'layout accordion horizontal vertical'

    # Cycle through layouts (Alt+Space)
    alt-space = 'layout tiles horizontal vertical'

    # Local workspaces by monitor position. 1-9 on the first, 10-19 on the second.
    alt-0 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 0'
    alt-1 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 1'
    alt-2 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 2'
    alt-3 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 3'
    alt-4 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 4'
    alt-5 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 5'
    alt-6 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 6'
    alt-7 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 7'
    alt-8 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 8'
    alt-9 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh workspace 9'

    alt-shift-0 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 0'
    alt-shift-1 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 1'
    alt-shift-2 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 2'
    alt-shift-3 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 3'
    alt-shift-4 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 4'
    alt-shift-5 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 5'
    alt-shift-6 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 6'
    alt-shift-7 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 7'
    alt-shift-8 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 8'
    alt-shift-9 = 'exec-and-forget /bin/sh ~/.config/aerospace/local-workspace.sh move-node-to-workspace 9'


    # Monitor focus (Alt+comma/period in dwm)
    alt-comma = ['focus-monitor left', 'move-mouse monitor-lazy-center']
    alt-period = ['focus-monitor right', 'move-mouse monitor-lazy-center']

    # Move to monitor (Alt+Shift+comma/period in dwm)
    alt-shift-comma = 'move-node-to-monitor left'
    alt-shift-period = 'move-node-to-monitor right'

    # Reload config (Alt+Shift+r)
    alt-shift-r = 'reload-config'

    # Quit focused window (Alt+q)
    alt-q = 'close'

    # Brightness/volume (example bindings — need external tool for brightness)
    alt-a = 'exec-and-forget osascript -e "set volume output volume ((output volume of (get volume settings)) - 7)"'
    alt-s = 'exec-and-forget osascript -e "set volume output volume ((output volume of (get volume settings)) + 7)"'

    # Screenshot (Alt+Shift+x/s)
    alt-shift-x = 'exec-and-forget screencapture -i -s ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png'
    alt-shift-s = 'exec-and-forget screencapture -i ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png'

    # Enter resize mode (Alt+r)

[mode.resize.binding]
    h = 'resize width -50'
    j = 'resize height +50'
    k = 'resize height -50'
    l = 'resize width +50'
    enter = 'mode main'
    esc = 'mode main'

[workspace-to-monitor-force-assignment]
    1 = 1
    2 = 1
    3 = 1
    4 = 1
    5 = 1
    6 = 1
    7 = 1
    8 = 1
    9 = 1
    10 = 2
    11 = 2
    12 = 2
    13 = 2
    14 = 2
    15 = 2
    16 = 2
    17 = 2
    18 = 2
    19 = 2
```

### `.config/aerospace/local-workspace.sh`

```sh
#!/bin/sh
set -eu
cli=/opt/homebrew/bin/aerospace
case "$1" in workspace|move-node-to-workspace) ;; *) exit 2 ;; esac
case "$2" in [0-9]) ;; *) exit 2 ;; esac
monitor=$("$cli" list-monitors --focused --format '%{monitor-id}')
case "$monitor" in 1|2) ;; *) exit 1 ;; esac
target=$(( (monitor - 1) * 10 + $2 ))
# Keep the original Option-0 alias on the built-in display.
if [ "$target" -eq 0 ]; then target=1; fi
exec "$cli" "$1" "$target"
```

### `.config/aerospace/window-at-pointer.sh`

```sh
#!/bin/sh
set -eu
cli=/opt/homebrew/bin/aerospace
id=${AEROSPACE_WINDOW_ID:-}
case "$id" in ''|*[!0-9]*) exit 0 ;; esac
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
target=$("$cli" list-monitors --mouse --format '%{monitor-id}')
case "$target" in ''|*[!0-9]*) exit 0 ;; esac
# Include standalone floating windows managed by AeroSpace.
info=$("$cli" list-windows --all --format '%{window-id} %{monitor-id} %{window-layout}' | /usr/bin/awk -v id="$id" '$1==id {print $2,$3}')
case "$info" in ''|"$target "*) exit 0 ;; esac
if [ "$("$cli" list-windows --focused --format '%{window-id}')" = "$id" ]; then
    exec "$cli" move-node-to-monitor --window-id "$id" --focus-follows-window "$target"
fi
exec "$cli" move-node-to-monitor --window-id "$id" "$target"
```

### `.gitignore`

```text
.DS_Store
._*
*.app/
*.log
*.backup*
*.bak
*.local
.env*
.build/
__pycache__/
staged/
```

### `LaunchAgents/com.aerospace.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.aerospace</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Applications/AeroSpace.app/Contents/MacOS/AeroSpace</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
```

### `PointerPanels/Info.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>PointerPanels</string>
<key>CFBundleExecutable</key><string>PointerPanels</string>
<key>CFBundleIdentifier</key><string>local.pointerpanels.agent</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSUIElement</key><true/>
<key>NSAccessibilityUsageDescription</key><string>Place new standalone dialogs on the display containing the pointer.</string>
</dict></plist>
```

### `PointerPanels/PointerPanels.swift`

```swift
import AppKit
import ApplicationServices
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let status = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/PointerPanels.log")
func report(_ msg:String) {
    try? ("\(Date()) \(msg)\n").write(to:status,atomically:true,encoding:.utf8)
}
func attr(_ w:AXUIElement,_ key:String)->CFTypeRef? {
    var v:CFTypeRef?
    AXUIElementCopyAttributeValue(w,key as CFString,&v)
    return v
}
func point(_ w:AXUIElement)->CGPoint? {
    guard let v=attr(w,kAXPositionAttribute),CFGetTypeID(v)==AXValueGetTypeID() else{return nil}
    var p=CGPoint.zero
    return AXValueGetValue(v as! AXValue,.cgPoint,&p) ? p:nil
}
struct Pending {
    let screen:CGRect
    var tries=0
}
var pending=[Int:Pending]()
var seen=Set<Int>()
var initial=true
var trusted=false
func scan() {
    guard AXIsProcessTrusted() else {if trusted {report("Permission missing");trusted=false};return}
    if !trusted {trusted=true;report("Ready")}
    let screens=NSScreen.screens
    guard screens.count>1, let screen=screens.first(where:{$0.frame.contains(NSEvent.mouseLocation)}),
          let top=screens.first?.frame.maxY,
          let list=CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]] else{return}
    let f=screen.visibleFrame
    let dest=CGRect(x:f.minX,y:top-f.maxY,width:f.width,height:f.height)
    for row in list {
        guard let id=row["kCGWindowNumber"] as? Int, let pid=row["kCGWindowOwnerPID"] as? Int32,
              let level=row["kCGWindowLayer"] as? Int,[3,8,0].contains(level),
              let b=row["kCGWindowBounds"] as? [String:CGFloat],
              let x=b["X"],let y=b["Y"],let width=b["Width"],let height=b["Height"],
              width>=150,height>=90 else{continue}
        let fresh=seen.insert(id).inserted
        if fresh {
            guard let proc=NSRunningApplication(processIdentifier:pid),proc.activationPolicy == .regular else{continue}
            let firefox=proc.bundleIdentifier=="org.mozilla.firefox" && level==8
            if initial && !firefox {continue}
            if level==0 && !proc.isActive {continue}
            pending[id]=Pending(screen:dest)
        }
        guard var job=pending.removeValue(forKey:id), job.tries<9,
              let proc=NSRunningApplication(processIdentifier:pid) else{continue}
        let target=job.screen
        let here=target.contains(CGPoint(x:x+width/2,y:y+height/2))
        if here && level != 8 {continue}
        if level==0 && job.tries==0 {job.tries+=1;pending[id]=job;continue}
        job.tries+=1
        pending[id]=job
        let ax=AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(ax,0.2)
        guard let windows=attr(ax,kAXWindowsAttribute) as? [AXUIElement],
              let win=windows.first(where:{guard let p=point($0) else{return false};return abs(p.x-x)<4 && abs(p.y-y)<4}) else{
            if level==8 {report("Panel \(id) waiting for accessible window, attempt \(job.tries)")}
            continue
        }
        let role=attr(win,kAXSubroleAttribute) as? String ?? ""
        guard (attr(win,kAXRoleAttribute) as? String)=="AXWindow",
              level==8 || role=="AXDialog" || role=="AXSystemDialog" || (level==3 && role=="AXFloatingWindow") else{pending[id]=nil;continue}
        if !here {
            var p=CGPoint(x:max(target.minX,target.midX-width/2).rounded(),y:max(target.minY,target.midY-height/2).rounded())
            guard let v=AXValueCreate(.cgPoint,&p) else{continue}
            let err=AXUIElementSetAttributeValue(win,kAXPositionAttribute as CFString,v)
            report("Panel \(id) \(role) move result \(err.rawValue)")
            if err != .success {continue}
        }
        if proc.isActive || (level==8 && proc.bundleIdentifier=="org.mozilla.firefox" && windows.count==1) {
            if !proc.isActive {proc.activate(options:[])}
            AXUIElementPerformAction(win,kAXRaiseAction as CFString)
            AXUIElementSetAttributeValue(win,kAXFocusedAttribute as CFString,kCFBooleanTrue)
        }
        if here || job.tries>=9 {pending[id]=nil;report("Panel \(id) \(role) on target display")}
    }
    initial=false
    let live=Set(list.compactMap{$0["kCGWindowNumber"] as? Int})
    pending=pending.filter{live.contains($0.key)}
    if seen.count>20000 {seen.formIntersection(live)}
}
if !AXIsProcessTrusted() {
    report("Waiting for Accessibility")
    _=AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt":true] as CFDictionary)
}
Timer.scheduledTimer(withTimeInterval:0.25,repeats:true){_ in scan()}.tolerance=0.04
app.run()
```

### `login-items.applescript`

```applescript
-- Run after installing both apps. Repeated runs skip existing entries.
set pointerPath to (POSIX path of (path to home folder)) & "Applications/PointerPanels.app"
set appPaths to {pointerPath, "/Applications/MonitorControl.app"}
repeat with itemPath in appPaths
    set appPath to contents of itemPath
    do shell script "test -d " & quoted form of appPath
end repeat
tell application "System Events"
    repeat with itemPath in appPaths
        set appPath to contents of itemPath
        if appPath is not in (path of every login item) then
            make new login item at end of login items with properties {path:appPath, hidden:false}
        end if
        if appPath is not in (path of every login item) then error "Could not register " & appPath
    end repeat
end tell
return "PointerPanels and MonitorControl are in Open at Login."
```

### `preferences/keyboard.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.keyboard.modifiermapping.1452-592-0</key>
	<array>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771299</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771298</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771302</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771303</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771298</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771299</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771303</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771302</integer>
		</dict>
	</array>
	<key>com.apple.keyboard.modifiermapping.1452-835-0</key>
	<array>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771296</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771296</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771302</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771303</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771300</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771300</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771299</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771298</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771303</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771302</integer>
		</dict>
		<dict>
			<key>HIDKeyboardModifierMappingDst</key>
			<integer>30064771298</integer>
			<key>HIDKeyboardModifierMappingSrc</key>
			<integer>30064771299</integer>
		</dict>
	</array>
</dict>
</plist>
```

### `preferences/macOS.json`

```json
{
  "NSGlobalDomain": {
    "com.apple.mouse.scaling": 0.125,
    "com.apple.scrollwheel.scaling": 0.3125,
    "com.apple.mouse.doubleClickThreshold": 5.0,
    "AppleKeyboardUIMode": 2
  },
  "com.apple.AppleMultitouchTrackpad": {
    "Clicking": 1,
    "DragLock": 0,
    "Dragging": 0,
    "TrackpadThreeFingerDrag": 0,
    "TrackpadMomentumScroll": 1,
    "TrackpadThreeFingerHorizSwipeGesture": 2,
    "TrackpadThreeFingerVertSwipeGesture": 2,
    "TrackpadFourFingerHorizSwipeGesture": 2,
    "TrackpadFourFingerVertSwipeGesture": 2,
    "TrackpadTwoFingerFromRightEdgeSwipeGesture": 3
  },
  "bobko.aerospace": {
    "displayStyle": "squares"
  },
  "app.monitorcontrol.MonitorControl": {
    "keyboardBrightness": 0,
    "multiKeyboardBrightness": 0
  }
}
```

### `preferences/mouse-fix.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>General</key>
	<dict>
		<key>buttonKillSwitch</key>
		<false/>
		<key>checkForPrereleases</key>
		<false/>
		<key>checkForUpdates</key>
		<true/>
		<key>lockPointerDuringDrag</key>
		<false/>
		<key>scrollKillSwitch</key>
		<false/>
		<key>showMenuBarItem</key>
		<true/>
	</dict>
	<key>Pointer</key>
	<dict>
		<key>acceleration</key>
		<real>0.6875</real>
		<key>sensitivity</key>
		<integer>1</integer>
		<key>useSystemAcceleration</key>
		<false/>
	</dict>
	<key>Remaps</key>
	<array>
		<dict>
			<key>effect</key>
			<dict>
				<key>type</key>
				<string>symbolicHotkey</string>
				<key>variant</key>
				<integer>32</integer>
			</dict>
			<key>modifiers</key>
			<dict/>
			<key>trigger</key>
			<dict>
				<key>button</key>
				<integer>4</integer>
				<key>duration</key>
				<string>click</string>
				<key>level</key>
				<integer>1</integer>
			</dict>
		</dict>
		<dict>
			<key>effect</key>
			<dict>
				<key>modifiedScrollEffectModification</key>
				<string>fourFingerPinch</string>
			</dict>
			<key>modifiers</key>
			<dict>
				<key>buttonModifiers</key>
				<array>
					<dict>
						<key>button</key>
						<integer>4</integer>
						<key>level</key>
						<integer>1</integer>
					</dict>
				</array>
			</dict>
			<key>trigger</key>
			<string>scrollTrigger</string>
		</dict>
		<dict>
			<key>effect</key>
			<dict>
				<key>modifiedDragType</key>
				<string>threeFingerSwipe</string>
			</dict>
			<key>modifiers</key>
			<dict>
				<key>buttonModifiers</key>
				<array>
					<dict>
						<key>button</key>
						<integer>4</integer>
						<key>level</key>
						<integer>1</integer>
					</dict>
				</array>
			</dict>
			<key>trigger</key>
			<string>dragTrigger</string>
		</dict>
		<dict>
			<key>effect</key>
			<dict>
				<key>type</key>
				<string>symbolicHotkey</string>
				<key>variant</key>
				<integer>32</integer>
			</dict>
			<key>modifiers</key>
			<dict/>
			<key>trigger</key>
			<dict>
				<key>button</key>
				<integer>5</integer>
				<key>duration</key>
				<string>click</string>
				<key>level</key>
				<integer>1</integer>
			</dict>
		</dict>
		<dict>
			<key>effect</key>
			<dict>
				<key>modifiedScrollEffectModification</key>
				<string>zoom</string>
			</dict>
			<key>modifiers</key>
			<dict>
				<key>buttonModifiers</key>
				<array>
					<dict>
						<key>button</key>
						<integer>5</integer>
						<key>level</key>
						<integer>1</integer>
					</dict>
				</array>
			</dict>
			<key>trigger</key>
			<string>scrollTrigger</string>
		</dict>
		<dict>
			<key>effect</key>
			<dict>
				<key>modifiedDragType</key>
				<string>twoFingerSwipe</string>
			</dict>
			<key>modifiers</key>
			<dict>
				<key>buttonModifiers</key>
				<array>
					<dict>
						<key>button</key>
						<integer>5</integer>
						<key>level</key>
						<integer>1</integer>
					</dict>
				</array>
			</dict>
			<key>trigger</key>
			<string>dragTrigger</string>
		</dict>
	</array>
	<key>Scroll</key>
	<dict>
		<key>modifiers</key>
		<dict>
			<key>horizontal</key>
			<integer>131072</integer>
			<key>precise</key>
			<integer>524288</integer>
			<key>swift</key>
			<integer>262144</integer>
			<key>zoom</key>
			<integer>1048576</integer>
		</dict>
		<key>precise</key>
		<false/>
		<key>reverseDirection</key>
		<true/>
		<key>smooth</key>
		<string>off</string>
		<key>speed</key>
		<string>system</string>
		<key>trackpadSimulation</key>
		<false/>
	</dict>
</dict>
</plist>
```

### `prepare.py`

```python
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
shutil.copyfile(root / "LaunchAgents/com.aerospace.plist", agents / "com.aerospace.plist")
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
```

### `middleclick.py`

```python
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
```

### `LaunchAgents/local.MiddleClick.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.MiddleClick</string>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/open</string>
    <string>-g</string>
    <string>/Applications/MiddleClick.app</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
```
