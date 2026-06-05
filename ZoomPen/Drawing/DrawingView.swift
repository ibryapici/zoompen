import AppKit

@MainActor
class DrawingView: NSView {
    // Drawing states
    var strokes: [Stroke] = []
    var currentStroke: Stroke?
    
    var currentColor: NSColor = .red
    var currentWidth: CGFloat = 4.0
    var currentTool: DrawingTool = .pen
    
    // Zoom & Pan states
    var isZoomActive: Bool = false
    var zoomScale: CGFloat = 2.0
    var zoomCenter: CGPoint = .zero
    var frozenImage: CGImage?
    
    enum ZoomModeState {
        case panning
        case drawing
    }
    var zoomModeState: ZoomModeState = .panning
    
    private var trackingArea: NSTrackingArea?
    
    override var isFlipped: Bool {
        return true // Top-left origin to match screen and mouse coordinates
    }
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        
        // Initial zoom center is screen center
        zoomCenter = CGPoint(x: frameRect.midX, y: frameRect.midY)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        
        if let existing = trackingArea {
            removeTrackingArea(existing)
        }
        
        let options: NSTrackingArea.Options = [.activeAlways, .mouseMoved, .inVisibleRect]
        let newArea = NSTrackingArea(rect: bounds, options: options, owner: self, userInfo: nil)
        addTrackingArea(newArea)
        self.trackingArea = newArea
    }
    
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        let context = NSGraphicsContext.current?.cgContext
        context?.saveGState()
        
        if isZoomActive {
            // Apply scale and translation around zoomCenter
            context?.translateBy(x: zoomCenter.x, y: zoomCenter.y)
            context?.scaleBy(x: zoomScale, y: zoomScale)
            context?.translateBy(x: -zoomCenter.x, y: -zoomCenter.y)
            
            // Draw frozen screen image
            if let image = frozenImage {
                let nsImage = NSImage(cgImage: image, size: bounds.size)
                nsImage.draw(in: bounds)
            }
        }
        
        // Draw completed strokes
        for stroke in strokes {
            drawStroke(stroke)
        }
        
        // Draw current active stroke
        if let current = currentStroke {
            drawStroke(current)
        }
        
        context?.restoreGState()
    }
    
    private func drawStroke(_ stroke: Stroke) {
        guard !stroke.points.isEmpty else { return }
        
        let color: NSColor
        if stroke.tool == .highlighter {
            color = stroke.color.withAlphaComponent(0.4)
        } else {
            color = stroke.color
        }
        
        color.setStroke()
        
        switch stroke.tool {
        case .pen, .highlighter:
            let path = NSBezierPath()
            path.lineWidth = stroke.width
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            
            path.move(to: stroke.points[0])
            for i in 1..<stroke.points.count {
                path.line(to: stroke.points[i])
            }
            path.stroke()
            
        case .rect:
            guard stroke.points.count >= 2 else { return }
            let start = stroke.points.first!
            let end = stroke.points.last!
            
            let rect = NSRect(
                x: min(start.x, end.x),
                y: min(start.y, end.y),
                width: abs(start.x - end.x),
                height: abs(start.y - end.y)
            )
            
            let path = NSBezierPath(rect: rect)
            path.lineWidth = stroke.width
            path.stroke()
            
        case .arrow:
            guard stroke.points.count >= 2 else { return }
            let start = stroke.points.first!
            let end = stroke.points.last!
            
            drawArrow(from: start, to: end, width: stroke.width, strokeColor: color)
        }
    }
    
    private func drawArrow(from start: CGPoint, to end: CGPoint, width: CGFloat, strokeColor: NSColor) {
        let path = NSBezierPath()
        path.lineWidth = width
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        
        path.move(to: start)
        path.line(to: end)
        path.stroke()
        
        // Arrowhead calculations
        let arrowLength: CGFloat = width * 4.0 + 8.0
        let arrowWidth: CGFloat = width * 3.0 + 6.0
        
        let dx = end.x - start.x
        let dy = end.y - start.y
        let distance = sqrt(dx*dx + dy*dy)
        guard distance > 0 else { return }
        
        let ux = dx / distance
        let uy = dy / distance
        
        // Point where arrowhead starts split on the shaft
        let shaftEnd = CGPoint(
            x: end.x - ux * arrowLength,
            y: end.y - uy * arrowLength
        )
        
        // Left and right head tips
        let leftTip = CGPoint(
            x: shaftEnd.x - uy * (arrowWidth / 2),
            y: shaftEnd.y + ux * (arrowWidth / 2)
        )
        
        let rightTip = CGPoint(
            x: shaftEnd.x + uy * (arrowWidth / 2),
            y: shaftEnd.y - ux * (arrowWidth / 2)
        )
        
        let arrowHead = NSBezierPath()
        arrowHead.move(to: end)
        arrowHead.line(to: leftTip)
        arrowHead.line(to: rightTip)
        arrowHead.close()
        
        strokeColor.setFill()
        arrowHead.fill()
    }
    
    // Convert raw window/view coordinate to canvas coordinate based on current zoom transform
    private func canvasPoint(from point: CGPoint) -> CGPoint {
        guard isZoomActive else { return point }
        let x = (point.x - zoomCenter.x) / zoomScale + zoomCenter.x
        let y = (point.y - zoomCenter.y) / zoomScale + zoomCenter.y
        return CGPoint(x: x, y: y)
    }
    
    // MARK: - Mouse Event Handling
    
    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        
        if isZoomActive {
            if zoomModeState == .panning {
                zoomModeState = .drawing
            }
        }
        
        let drawPoint = canvasPoint(from: point)
        currentStroke = Stroke(
            points: [drawPoint],
            color: currentColor,
            width: currentWidth,
            tool: currentTool
        )
        needsDisplay = true
    }
    
    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let drawPoint = canvasPoint(from: point)
        
        guard var stroke = currentStroke else { return }
        
        if stroke.tool == .pen || stroke.tool == .highlighter {
            stroke.points.append(drawPoint)
        } else {
            // Shapes (rect, arrow) use only first and last point
            if stroke.points.count < 2 {
                stroke.points.append(drawPoint)
            } else {
                stroke.points[1] = drawPoint
            }
        }
        
        currentStroke = stroke
        needsDisplay = true
    }
    
    override func mouseUp(with event: NSEvent) {
        if let stroke = currentStroke {
            strokes.append(stroke)
            currentStroke = nil
            needsDisplay = true
        }
    }
    
    override func mouseMoved(with event: NSEvent) {
        guard isZoomActive && zoomModeState == .panning else { return }
        let point = convert(event.locationInWindow, from: nil)
        zoomCenter = point
        needsDisplay = true
    }
    
    override func rightMouseDown(with event: NSEvent) {
        if isZoomActive {
            if zoomModeState == .drawing {
                // Cancel current stroke and go back to panning mode
                currentStroke = nil
                zoomModeState = .panning
                needsDisplay = true
            } else {
                // Exit zoom mode completely
                AppModeManager.shared.exitOverlay()
            }
        }
    }
    
    override func scrollWheel(with event: NSEvent) {
        guard isZoomActive else {
            super.scrollWheel(with: event)
            return
        }
        
        // Adjust zoom scale based on scrolling
        let delta = event.scrollingDeltaY
        if delta > 0 {
            zoomScale = min(zoomScale + 0.1, 5.0)
        } else if delta < 0 {
            zoomScale = max(zoomScale - 0.1, 1.0)
        }
        needsDisplay = true
    }
    
    // MARK: - Actions
    
    func clear() {
        strokes.removeAll()
        currentStroke = nil
        needsDisplay = true
    }
    
    func undo() {
        if !strokes.isEmpty {
            strokes.removeLast()
            needsDisplay = true
        }
    }
}
