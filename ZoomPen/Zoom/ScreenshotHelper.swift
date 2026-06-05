import ScreenCaptureKit
import AppKit

@MainActor
class ScreenshotHelper {
    static func captureScreen(_ screen: NSScreen) async throws -> CGImage {
        guard let displayID = screen.displayID else {
            throw NSError(domain: "ScreenshotHelper", code: 1, userInfo: [NSLocalizedDescriptionKey: "Ekran ID'si bulunamadı."])
        }
        
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        guard let display = content.displays.first(where: { $0.displayID == displayID }) else {
            throw NSError(domain: "ScreenshotHelper", code: 2, userInfo: [NSLocalizedDescriptionKey: "Eşleşen SCDisplay bulunamadı."])
        }
        
        let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
        
        let configuration = SCStreamConfiguration()
        let scale = screen.backingScaleFactor
        configuration.width = Int(CGFloat(display.width) * scale)
        configuration.height = Int(CGFloat(display.height) * scale)
        configuration.showsCursor = true
        
        return try await withCheckedThrowingContinuation { continuation in
            SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration) { image, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let image = image {
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: NSError(domain: "ScreenshotHelper", code: 3, userInfo: [NSLocalizedDescriptionKey: "Ekran görüntüsü alınamadı."]))
                }
            }
        }
    }
}

extension NSScreen {
    var displayID: CGDirectDisplayID? {
        return deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }
}
