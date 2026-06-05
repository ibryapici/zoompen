import AppKit
import SwiftUI

@MainActor
class OverlayWindow: NSWindow {
    let drawingState = DrawingState()
    
    init(screen: NSScreen) {
        let frame = screen.frame
        
        super.init(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = false
        
        // Put the window on top of the status bar and everything else (dock, menu, etc.)
        self.level = NSWindow.Level(Int(CGWindowLevelForKey(.maximumWindow)))
        
        // Ensure it's active across all virtual desktops (Spaces) and fullscreen apps
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        
        self.acceptsMouseMovedEvents = true
        self.ignoresMouseEvents = false // Active drawing view should intercept clicks
        
        let overlayView = DrawingOverlayView(state: drawingState, onExit: {
            AppModeManager.shared.exitOverlay()
        })
        
        self.contentView = NSHostingView(rootView: overlayView)
    }
    
    // Allow key window status so we can receive keyboard events (like ESC, Undo, etc.)
    override var canBecomeKey: Bool {
        return true
    }
    
    // Prevent ESC from triggering the default AppKit cancelOperation: responder chain,
    // which can cause the window — and eventually the app — to close itself.
    override func cancelOperation(_ sender: Any?) {
        AppModeManager.shared.exitOverlay()
    }
    
    // Handle keyboard events when the overlay is active
    override func keyDown(with event: NSEvent) {
        let keyCode = event.keyCode
        let flags = event.modifierFlags
        
        if keyCode == 53 { // ESC
            AppModeManager.shared.exitOverlay()
        } else if keyCode == 6 && flags.contains(.command) { // Cmd + Z (Undo)
            drawingState.onUndo?()
        } else if keyCode == 8 { // 'C' key (Clear)
            drawingState.onClear?()
        } else if keyCode == 1 && flags.contains(.command) { // Cmd + S (Save/Export)
            if let drawingView = AppModeManager.shared.activeDrawingView {
                Exporter.exportPNG(from: drawingView)
            }
        } else {
            super.keyDown(with: event)
        }
    }
}

