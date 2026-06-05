import AppKit
import UserNotifications

@MainActor
class Exporter {
    static func exportPNG(from view: DrawingView) {
        guard let window = view.window else {
            print("Error: View window is nil")
            return
        }
        
        if view.isZoomActive {
            // Zoom mode: frozenImage already contains the background
            renderAndSave(view: view, backgroundImage: nil, window: window)
        } else {
            // Draw-only mode: capture the screen behind the overlay first,
            // then composite the drawing strokes on top.
            guard let screen = window.screen ?? NSScreen.main else {
                print("Error: No screen found")
                return
            }
            
            // Temporarily hide the overlay so the screenshot doesn't include it
            window.orderOut(nil)
            
            Task {
                do {
                    let bgImage = try await ScreenshotHelper.captureScreen(screen)
                    
                    // Re-show the overlay
                    window.makeKeyAndOrderFront(nil)
                    NSApp.activate(ignoringOtherApps: true)
                    
                    renderAndSave(view: view, backgroundImage: bgImage, window: window)
                } catch {
                    print("Failed to capture background: \(error.localizedDescription)")
                    // Re-show the overlay even on failure
                    window.makeKeyAndOrderFront(nil)
                    NSApp.activate(ignoringOtherApps: true)
                    // Fallback: save without background
                    renderAndSave(view: view, backgroundImage: nil, window: window)
                }
            }
        }
    }
    
    private static func renderAndSave(view: DrawingView, backgroundImage: CGImage?, window: NSWindow) {
        let scale = window.backingScaleFactor
        let size = view.bounds.size
        let pixelWidth = Int(size.width * scale)
        let pixelHeight = Int(size.height * scale)
        
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelWidth,
            pixelsHigh: pixelHeight,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            print("Failed to create NSBitmapImageRep")
            return
        }
        
        rep.size = size
        
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        
        // Draw background image first (either captured screen or frozen zoom image)
        if let bgImage = backgroundImage {
            let nsImage = NSImage(cgImage: bgImage, size: size)
            nsImage.draw(in: NSRect(origin: .zero, size: size))
        }
        
        // Render the drawing strokes on top
        view.draw(view.bounds)
        
        NSGraphicsContext.restoreGraphicsState()
        
        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            print("Failed to get PNG representation")
            return
        }
        
        // Filename: ZoomPen-YYYY-MM-DD-HHmmss.png
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let dateString = formatter.string(from: Date())
        let filename = "ZoomPen-\(dateString).png"
        
        let fileManager = FileManager.default
        guard let desktopURL = fileManager.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            print("Failed to find Desktop directory")
            return
        }
        
        let fileURL = desktopURL.appendingPathComponent(filename)
        
        do {
            try pngData.write(to: fileURL)
            print("Successfully saved screenshot to: \(fileURL.path)")
            showNotification(filepath: fileURL.path)
            
            // Trigger a quick flash animation on the window for feedback
            triggerFlashAnimation(on: window)
        } catch {
            print("Failed to write PNG file: \(error.localizedDescription)")
        }
    }
    
    private static func showNotification(filepath: String) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            guard granted else { return }
            
            let content = UNMutableNotificationContent()
            content.title = "Ekran Kaydedildi"
            content.body = "Masaüstüne kaydedildi: \(URL(fileURLWithPath: filepath).lastPathComponent)"
            content.sound = .default
            
            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: nil
            )
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    private static func triggerFlashAnimation(on window: NSWindow) {
        guard let contentView = window.contentView else { return }
        
        // Create a temporary white view that fades out
        let flashView = NSView(frame: contentView.bounds)
        flashView.wantsLayer = true
        flashView.layer?.backgroundColor = NSColor.white.cgColor
        flashView.alphaValue = 0.8
        
        contentView.addSubview(flashView)
        
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.3
            flashView.animator().alphaValue = 0.0
        }, completionHandler: {
            flashView.removeFromSuperview()
        })
    }
}
