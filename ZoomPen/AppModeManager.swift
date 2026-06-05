import AppKit

enum AppMode: Sendable {
    case idle
    case drawing
    case zoomed
}

struct ZoomParams: Sendable {
    var isZoomActive: Bool
    var frozenImage: CGImage?
    var zoomScale: CGFloat
    var zoomCenter: CGPoint
}

@MainActor
class AppModeManager {
    static let shared = AppModeManager()
    
    private var currentMode: AppMode = .idle
    private var overlayWindow: OverlayWindow?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    
    weak var activeDrawingView: DrawingView?
    var zoomParams: ZoomParams?
    
    private init() {}
    
    func start() {
        setupEventTap()
    }
    
    private func setupEventTap() {
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                if type == .keyDown {
                    let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
                    let flags = event.flags
                    
                    let isCmd = flags.contains(.maskCommand)
                    let isOption = flags.contains(.maskAlternate)
                    
                    if isCmd && isOption {
                        if keyCode == 2 { // 'D'
                            DispatchQueue.main.async {
                                AppModeManager.shared.toggleDrawingMode()
                            }
                        } else if keyCode == 6 { // 'Z'
                            DispatchQueue.main.async {
                                AppModeManager.shared.toggleZoomMode()
                            }
                        }
                    }
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: nil
        ) else {
            print("Failed to create event tap. Make sure Accessibility and Input Monitoring permissions are enabled.")
            PermissionsManager.shared.isEventTapCreated = false
            return
        }
        
        PermissionsManager.shared.isEventTapCreated = true
        self.eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        self.runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }
    
    func toggleDrawingMode() {
        if currentMode == .drawing {
            exitOverlay()
        } else {
            enterDrawingMode()
        }
    }
    
    func toggleZoomMode() {
        if currentMode == .zoomed {
            exitOverlay()
        } else {
            enterZoomMode()
        }
    }
    
    private func enterDrawingMode() {
        exitOverlay()
        currentMode = .drawing
        showOverlay(frozenImage: nil)
    }
    
    private func enterZoomMode() {
        exitOverlay()
        currentMode = .zoomed
        
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }) ?? NSScreen.main else {
            currentMode = .idle
            return
        }
        
        Task {
            do {
                let image = try await ScreenshotHelper.captureScreen(screen)
                self.showOverlay(frozenImage: image)
            } catch {
                print("Failed to capture screen: \(error.localizedDescription)")
                self.currentMode = .idle
            }
        }
    }
    
    private func showOverlay(frozenImage: CGImage?) {
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }) ?? NSScreen.main else {
            return
        }
        
        if let image = frozenImage {
            let mouseLocationInScreen = NSEvent.mouseLocation
            let relativeX = mouseLocationInScreen.x - screen.frame.origin.x
            let relativeY = screen.frame.maxY - mouseLocationInScreen.y
            let initialCenter = CGPoint(x: relativeX, y: relativeY)
            
            self.zoomParams = ZoomParams(
                isZoomActive: true,
                frozenImage: image,
                zoomScale: 2.0,
                zoomCenter: initialCenter
            )
        } else {
            self.zoomParams = ZoomParams(
                isZoomActive: false,
                frozenImage: nil,
                zoomScale: 1.0,
                zoomCenter: .zero
            )
        }
        
        let window = OverlayWindow(screen: screen)
        window.makeKeyAndOrderFront(nil)
        self.overlayWindow = window
        
        // Uygulamayı ön plana çıkararak klavye olaylarını almasını sağlayalım
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func exitOverlay() {
        // Use orderOut instead of close() to avoid triggering macOS
        // applicationShouldTerminateAfterLastWindowClosed lifecycle.
        // close() sends windowWillClose notifications and can interact
        // with termination logic; orderOut simply hides the window.
        overlayWindow?.orderOut(nil)
        overlayWindow = nil
        zoomParams = nil
        activeDrawingView = nil
        currentMode = .idle
    }
}
