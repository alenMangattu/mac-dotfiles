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
