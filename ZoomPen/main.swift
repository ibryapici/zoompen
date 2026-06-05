import AppKit

// AppDelegate must be kept alive with a strong global reference.
// NSApplication.delegate is a WEAK property — if the only strong reference
// is a local variable, Swift 6 ARC may release it prematurely, causing
// applicationShouldTerminateAfterLastWindowClosed to never be called.
let appDelegate = AppDelegate()

let app = NSApplication.shared
app.delegate = appDelegate
app.run()
