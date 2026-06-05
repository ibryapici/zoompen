import AppKit
import SwiftUI

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var statusItem: NSStatusItem?
    var onboardingWindow: NSWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        // Always initialize operations so the status item menu and hotkeys are registered
        initializeApplicationOperations()
        checkPermissionsAndRun()
    }
    
    func setupStatusItem() {
        // Create the system status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Use a standard SF Symbol for drawing/annotation
            button.image = NSImage(systemSymbolName: "pencil.and.outline", accessibilityDescription: "ZoomPen")
            button.action = #selector(statusBarButtonClicked(_:))
            button.target = self
        }
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Zoom & Çizim Yap (Opt + Cmd + Z)", action: #selector(startZoomAndDraw), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Sadece Çizim Yap (Opt + Cmd + D)", action: #selector(startDrawOnly), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Ayarlar...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "ZoomPen'den Çık", action: #selector(quitApp), keyEquivalent: "q"))
        
        statusItem?.menu = menu
    }
    
    @objc func statusBarButtonClicked(_ sender: Any?) {
        // Left click menu behaves normally. Right click or option-click could trigger direct draw if needed.
    }
    
    @objc func startZoomAndDraw() {
        AppModeManager.shared.toggleZoomMode()
    }
    
    @objc func startDrawOnly() {
        AppModeManager.shared.toggleDrawingMode()
    }
    
    @objc func openSettings() {
        print("Ayarlar paneli açıldı.")
    }
    
    @objc func quitApp() {
        NSApp.terminate(nil)
    }
    
    func checkPermissionsAndRun() {
        let hasScreen = PermissionsManager.shared.hasScreenCapturePermission()
        let hasAccess = PermissionsManager.shared.hasAccessibilityPermission()
        
        if !hasScreen || !hasAccess {
            showOnboarding()
        }
    }
    
    func showOnboarding() {
        if onboardingWindow != nil {
            onboardingWindow?.makeKeyAndOrderFront(nil)
            return
        }
        
        // Temporarily change activation policy to show the window in the foreground and display a Dock icon
        NSApp.setActivationPolicy(.regular)
        
        let contentView = OnboardingView(onPermissionsGranted: { [weak self] in
            self?.onboardingWindow?.close()
            self?.onboardingWindow = nil
            
            // Revert back to accessory (menubar-only) mode
            NSApp.setActivationPolicy(.accessory)
        })
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 480),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.title = "ZoomPen İzin Kurulumu"
        window.contentView = NSHostingView(rootView: contentView)
        window.delegate = self // Set delegate to monitor when it closes
        window.makeKeyAndOrderFront(nil)
        window.level = .floating // Keep floating on top of other windows
        
        // Hide standard window buttons to keep the UI clean
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        
        self.onboardingWindow = window
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func initializeApplicationOperations() {
        print("Tüm izinler tamam. ZoomPen çalışıyor!")
        AppModeManager.shared.start()
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
    
    // Revert activation policy when onboarding window is closed via ESC or 'X' button
    func windowWillClose(_ notification: Notification) {
        if let window = notification.object as? NSWindow, window == onboardingWindow {
            onboardingWindow = nil
            NSApp.setActivationPolicy(.accessory)
        }
    }
}
