import Foundation
import CoreGraphics
import ApplicationServices
import AppKit

@MainActor
final class PermissionsManager {
    static let shared = PermissionsManager()
    
    /// Track whether the event tap was successfully created
    var isEventTapCreated: Bool = false
    
    private init() {}
    
    /// Checks if the app has screen capture (screen recording) permission.
    func hasScreenCapturePermission() -> Bool {
        return CGPreflightScreenCaptureAccess()
    }
    
    /// Requests screen capture permission from the user.
    func requestScreenCapturePermission() {
        CGRequestScreenCaptureAccess()
    }
    
    /// Checks if the app has accessibility permission (required for CGEventTap).
    /// - Parameter prompt: If true, macOS will prompt the user if permission is missing.
    func hasAccessibilityPermission(prompt: Bool = false) -> Bool {
        let key = "AXTrustedCheckOptionPrompt" as CFString
        let options = [key: prompt] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
    
    /// Checks if input monitoring (keyboard capture) is working.
    /// There is no direct API for this on macOS — the only reliable way is to
    /// check whether CGEventTap creation succeeded.
    func hasInputMonitoringPermission() -> Bool {
        return isEventTapCreated
    }
    
    /// Directs the user to the appropriate Privacy pane in System Settings.
    func openSystemSettings(forScreenRecording: Bool) {
        let urlString: String
        if forScreenRecording {
            urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
        } else {
            urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        }
        
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
    
    /// Opens the Input Monitoring pane in System Settings.
    func openInputMonitoringSettings() {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}
