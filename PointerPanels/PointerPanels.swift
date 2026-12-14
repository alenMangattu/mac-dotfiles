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
