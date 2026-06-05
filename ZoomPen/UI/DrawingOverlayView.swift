import SwiftUI
import AppKit

struct DrawingOverlayView: View {
    @ObservedObject var state: DrawingState
    var onExit: () -> Void
    
    var body: some View {
        ZStack {
            // Drawing Canvas
            DrawingCanvasView(state: state)
                .ignoresSafeArea()
            
            // Floating Toolbar
            VStack {
                Spacer()
                
                HStack(spacing: 20) {
                    // Tool Selection
                    HStack(spacing: 8) {
                        toolButton(.pen, icon: "pencil")
                        toolButton(.highlighter, icon: "highlighter")
                        toolButton(.arrow, icon: "arrow.up.forward")
                        toolButton(.rect, icon: "square")
                    }
                    
                    Divider()
                        .frame(height: 24)
                        .background(Color.white.opacity(0.2))
                    
                    // Color Picker
                    HStack(spacing: 8) {
                        colorButton(.red, color: .red)
                        colorButton(.green, color: .green)
                        colorButton(.blue, color: .blue)
                        colorButton(.yellow, color: .yellow)
                        colorButton(.orange, color: .orange)
                        colorButton(.purple, color: .purple)
                    }
                    
                    Divider()
                        .frame(height: 24)
                        .background(Color.white.opacity(0.2))
                    
                    // Thickness
                    HStack(spacing: 12) {
                        thicknessButton(3.0, label: "İnce")
                        thicknessButton(6.0, label: "Orta")
                        thicknessButton(12.0, label: "Kalın")
                    }
                    
                    Divider()
                        .frame(height: 24)
                        .background(Color.white.opacity(0.2))
                    
                    // Actions (Undo, Clear, Save, Close)
                    HStack(spacing: 8) {
                        actionButton(icon: "arrow.uturn.backward") {
                            state.onUndo?()
                        }
                        .help("Geri Al (Cmd + Z)")
                        
                        actionButton(icon: "trash") {
                            state.onClear?()
                        }
                        .help("Temizle (C)")
                        
                        actionButton(icon: "camera.fill", color: .yellow) {
                            if let drawingView = AppModeManager.shared.activeDrawingView {
                                Exporter.exportPNG(from: drawingView)
                            }
                        }
                        .help("Kaydet (Cmd + S)")
                        
                        actionButton(icon: "xmark.circle.fill", color: .red) {
                            onExit()
                        }
                        .help("Kapat (Esc)")
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.4))
                        .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow).clipShape(Capsule()))
                        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.dark)
    }
    
    @ViewBuilder
    private func toolButton(_ tool: DrawingTool, icon: String) -> some View {
        Button(action: { state.currentTool = tool }) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(state.currentTool == tool ? .blue : .white)
                .frame(width: 32, height: 32)
                .background(state.currentTool == tool ? Color.blue.opacity(0.15) : Color.clear)
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func colorButton(_ nsColor: NSColor, color: Color) -> some View {
        Button(action: { state.currentColor = nsColor }) {
            Circle()
                .fill(color)
                .frame(width: 20, height: 20)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: state.currentColor == nsColor ? 2 : 0)
                )
                .shadow(radius: 2)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func thicknessButton(_ width: CGFloat, label: String) -> some View {
        Button(action: { state.currentWidth = width }) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(state.currentWidth == width ? .blue : .white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(state.currentWidth == width ? Color.blue.opacity(0.15) : Color.clear)
                .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func actionButton(icon: String, color: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(0.05))
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// SwiftUI wrapper for NSViewRepresentable DrawingView
struct DrawingCanvasView: NSViewRepresentable {
    @ObservedObject var state: DrawingState
    
    func makeNSView(context: Context) -> DrawingView {
        let view = DrawingView(frame: .zero)
        
        // Connect actions
        state.onUndo = { [weak view] in view?.undo() }
        state.onClear = { [weak view] in view?.clear() }
        
        // Set the active view in AppModeManager so it can trigger exports directly on it
        AppModeManager.shared.activeDrawingView = view
        
        return view
    }
    
    func updateNSView(_ nsView: DrawingView, context: Context) {
        nsView.currentColor = state.currentColor
        nsView.currentWidth = state.currentWidth
        nsView.currentTool = state.currentTool
        
        // Sync zoom parameters
        if let manager = AppModeManager.shared.zoomParams {
            nsView.isZoomActive = manager.isZoomActive
            nsView.frozenImage = manager.frozenImage
            // Don't override zoomScale and zoomCenter if they are already panning
            if nsView.frozenImage != nil && !nsView.isZoomActive {
                nsView.zoomScale = manager.zoomScale
                nsView.zoomCenter = manager.zoomCenter
            }
        }
    }
}
