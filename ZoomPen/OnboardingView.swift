import SwiftUI

struct OnboardingView: View {
    var onPermissionsGranted: () -> Void
    
    @State private var hasScreenRecording = false
    @State private var hasAccessibility = false
    @State private var hasInputMonitoring = false
    @State private var timer: Timer? = nil
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack(spacing: 12) {
                Image(systemName: "pencil.and.outline")
                    .font(.system(size: 36))
                    .foregroundColor(.blue) // Premium Accent Color
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("ZoomPen")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Text("Ekran Zoom ve Çizim Yardımcısı")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
            }
            .padding(.top, 16)
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            // Permissions List
            ScrollView {
                VStack(spacing: 16) {
                    permissionRow(
                        title: "Ekran Kaydı İzni",
                        description: "Zoom yapmak ve ekran görüntüsü alabilmek için gereklidir.",
                        isGranted: hasScreenRecording,
                        action: {
                            PermissionsManager.shared.requestScreenCapturePermission()
                        },
                        settingsAction: {
                            PermissionsManager.shared.openSystemSettings(forScreenRecording: true)
                        }
                    )
                    
                    permissionRow(
                        title: "Erişilebilirlik İzni",
                        description: "Kısayol tuşlarını yakalamak ve çizim modunu tetiklemek için gereklidir.",
                        isGranted: hasAccessibility,
                        action: {
                            _ = PermissionsManager.shared.hasAccessibilityPermission(prompt: true)
                        },
                        settingsAction: {
                            PermissionsManager.shared.openSystemSettings(forScreenRecording: false)
                        }
                    )
                    
                    permissionRow(
                        title: "Giriş İzleme (Input Monitoring)",
                        description: "Global kısayol tuşlarını (Option+Cmd+D/Z) her uygulamada yakalayabilmek için gereklidir.",
                        isGranted: hasInputMonitoring,
                        action: {
                            PermissionsManager.shared.openInputMonitoringSettings()
                        },
                        settingsAction: {
                            PermissionsManager.shared.openInputMonitoringSettings()
                        }
                    )
                }
            }
            .padding(.horizontal, 8)
            
            Spacer()
            
            // Footer Info
            Text("İzinleri Sistem Ayarları'ndan etkinleştirdikten sonra bu pencere otomatik olarak kapanacaktır.")
                .font(.system(size: 11))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)
        }
        .padding(24)
        .frame(width: 480, height: 480)
        .background(
            ZStack {
                Color(red: 0.08, green: 0.08, blue: 0.1)
                VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                    .opacity(0.4)
            }
            .ignoresSafeArea()
        )
        .preferredColorScheme(.dark)
        .onAppear {
            checkPermissions()
            startPermissionCheckTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    @ViewBuilder
    private func permissionRow(
        title: String,
        description: String,
        isGranted: Bool,
        action: @escaping () -> Void,
        settingsAction: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .center, spacing: 16) {
            Image(systemName: isGranted ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(isGranted ? .green : .orange)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            Spacer()
            
            if isGranted {
                Text("Etkin")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.green)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(6)
            } else {
                Button(action: {
                    action()
                    // Fallback to system settings after triggering request
                    settingsAction()
                }) {
                    Text("İzin Ver")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.blue)
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(10)
    }
    
    private func checkPermissions() {
        hasScreenRecording = PermissionsManager.shared.hasScreenCapturePermission()
        hasAccessibility = PermissionsManager.shared.hasAccessibilityPermission()
        hasInputMonitoring = PermissionsManager.shared.hasInputMonitoringPermission()
        
        // If input monitoring not granted, retry creating the event tap
        // (user may have just toggled it on in System Settings)
        if !hasInputMonitoring {
            AppModeManager.shared.start()
            hasInputMonitoring = PermissionsManager.shared.hasInputMonitoringPermission()
        }
        
        if hasScreenRecording && hasAccessibility && hasInputMonitoring {
            timer?.invalidate()
            onPermissionsGranted()
        }
    }
    
    private func startPermissionCheckTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
            checkPermissions()
        }
    }
}

// Helper for glassmorphic visual effect background in SwiftUI
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
