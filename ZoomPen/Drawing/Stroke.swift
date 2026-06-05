import AppKit

enum DrawingTool: Sendable {
    case pen
    case arrow
    case rect
    case highlighter
}

struct Stroke: Sendable {
    var points: [CGPoint]
    var color: NSColor
    var width: CGFloat
    var tool: DrawingTool
}
