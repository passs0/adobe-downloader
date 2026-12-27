import Foundation

/// 系统只提供 requiresApproval，不能可靠区分首次等待授权和用户后来关闭后台项目。
enum HelperServiceState: Equatable {
    case checking
    case notRegistered
    case requiresApproval
    case enabled
    case notFound
    case invalidBundle
    case invalidSignature
    case registrationFailed
    case connectionFailed
    case legacyDetected
    case adminFallback

    static var noFound: Self { .notRegistered }
    static var installed: Self { .enabled }

    var title: String {
        switch self {
        case .checking: return "Checking"
        case .notRegistered: return "Not registered"
        case .requiresApproval: return "Background approval required"
        case .enabled: return "Connected"
        case .notFound: return "Service not found"
        case .invalidBundle: return "Helper files or path are invalid"
        case .invalidSignature: return "Signature verification failed"
        case .registrationFailed: return "Registration failed"
        case .connectionFailed: return "Approved, but disconnected"
        case .legacyDetected: return "Legacy Helper migration required"
        case .adminFallback: return "Administrator Prompt Fallback"
        }
    }

    var guidance: String {
        switch self {
        case .checking: return "Checking system approval and the Helper connection."
        case .notRegistered: return "Click Enable Helper to register the background service needed for installation."
        case .requiresApproval: return Self.approvalGuidance
        case .enabled: return "The Helper connection is verified and ready for installation and uninstallation."
        case .notFound, .invalidBundle:
            return "The bundled Helper or its service configuration is unavailable. Download a complete copy of Adobe Downloader; do not move the Helper separately."
        case .invalidSignature:
            return "macOS cannot verify the app or Helper signature. Use a complete, properly signed release. Enabling background activity cannot fix a signature problem."
        case .registrationFailed:
            return "Registration did not complete, so the app may be absent from the background list. Copy the diagnostics and address the reported error before retrying."
        case .connectionFailed:
            return "Background activity is approved, but the Helper did not respond correctly. Try reconnecting first; if that fails, reregister the service."
        case .legacyDetected:
            return "A legacy system service was found. Migration stops it, backs up its files, and registers the Helper in the current app."
        case .adminFallback:
            return "Ad-hoc signed build: privileged operations will prompt for administrator authorization when needed instead of registering a background daemon."
        }
    }

    static var approvalGuidance: String {
        "Open System Settings → General → Login Items & Extensions. Allow Adobe Downloader under Allow in the Background or Background App Activity, not the Open at Login list above. Status is checked automatically when you return to the app."
    }
}
