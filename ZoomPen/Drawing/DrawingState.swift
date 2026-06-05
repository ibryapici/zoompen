import AppKit
import Combine

@MainActor
class DrawingState: ObservableObject {
    @Published var currentColor: NSColor = .red
    @Published var currentWidth: CGFloat = 4.0
    @Published var currentTool: DrawingTool = .pen
    
    var onUndo: (() -> Void)?
    var onClear: (() -> Void)?
}
