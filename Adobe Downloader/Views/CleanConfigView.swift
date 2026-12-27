import ServiceManagement
import SwiftUI

struct CleanConfigView: View {
    @State private var showConfirmation = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var chipInfo: String = ""

    private static let systemBuild: String = {
        var size = 0
        guard sysctlbyname("kern.osversion", nil, &size, nil, 0) == 0, size > 0 else {
            return ""
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.osversion", &buffer, &size, nil, 0) == 0 else {
            return ""
        }
        return String(cString: buffer)
    }()

    private var systemVersionText: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let versionNumber = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        guard !Self.systemBuild.isEmpty else { return "macOS \(versionNumber)" }
        return "macOS \(versionNumber) (\(Self.systemBuild))"
    }

    private func getChipInfo() -> String {
        var size = 0
        sysctlbyname("machdep.cpu.brand_string", nil, &size, nil, 0)
        var machine = [CChar](repeating: 0, count: size)
        sysctlbyname("machdep.cpu.brand_string", &machine, &size, nil, 0)
        let chipName = String(cString: machine)

        if chipName.contains("Apple") {
            return chipName
        } else {
            return chipName.components(separatedBy: "@")[0].trimmingCharacters(in: .whitespaces)
        }
    }

    var body: some View {
        SettingSection("System & Reset") {
            SettingRow(
                title: systemVersionText,
                subtitle: chipInfo.isEmpty ? "Loading hardware info…" : chipInfo,
                icon: "desktopcomputer",
                iconTint: .secondary
            ) {
                EmptyView()
            }

            SettingRowDivider()

            SettingRow(
                title: "Reset App",
                subtitle: "Clears all Adobe Downloader preferences and quits the app.",
                icon: "arrow.counterclockwise",
                iconTint: .red
            ) {
                Button("Reset…", role: .destructive) {
                    showConfirmation = true
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .alert("Reset Adobe Downloader?", isPresented: $showConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset & Quit", role: .destructive) {
                cleanConfig()
            }
        } message: {
            Text("This clears all app settings and quits Adobe Downloader.")
        }
        .alert("Reset Status", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            chipInfo = getChipInfo()
        }
    }

    private func cleanConfig() {
        Task {
            do {
                if let bundleID = Bundle.main.bundleIdentifier {
                    UserDefaults.standard.removePersistentDomain(forName: bundleID)
                    UserDefaults.standard.synchronize()
                }

                let fileManager = FileManager.default
                if let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                    let appDir = appSupportURL.appendingPathComponent("Adobe Downloader", isDirectory: true)
                    if fileManager.fileExists(atPath: appDir.path) {
                        try fileManager.removeItem(at: appDir)
                    }
                }

                if let bundleID = Bundle.main.bundleIdentifier,
                   let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first {
                    let cacheDir = cachesURL.appendingPathComponent(bundleID, isDirectory: true)
                    if fileManager.fileExists(atPath: cacheDir.path) {
                        try? fileManager.removeItem(at: cacheDir)
                    }
                }

                let service = SMAppService.daemon(plistName: "\(HelperManager.machServiceName).plist")
                if service.status == .enabled || service.status == .requiresApproval {
                    try? await service.unregister()
                }

                await MainActor.run {
                    AppDelegate.shouldTerminateImmediately = true
                    NSApp.terminate(nil)
                }
            } catch {
                await MainActor.run {
                    alertMessage = "Failed to reset configuration: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}

struct CleanupLog: Identifiable {
    let id = UUID()
    let timestamp: Date
    let command: String
    let status: LogStatus
    let message: String

    enum LogStatus {
        case running
        case success
        case error
        case cancelled
    }

    static func getCleanupDescription(for command: String) -> String {
        if let title = command.components(separatedBy: " | [Cleanup]").first,
           title != command,
           !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return title
        }

        if command.contains("Library/Logs") || command.contains("DiagnosticReports") {
            if command.contains("Adobe Creative Cloud") {
                return "Cleaning Creative Cloud logs…"
            } else if command.contains("CrashReporter") {
                return "Cleaning crash reports…"
            } else {
                return "Cleaning application logs…"
            }
        } else if command.contains("Library/Caches") {
            return "Cleaning cache files…"
        } else if command.contains("Library/Preferences") {
            return "Cleaning preference files…"
        } else if command.contains("Applications") {
            if command.contains("Creative Cloud") {
                return "Removing Creative Cloud app…"
            } else {
                return "Removing Adobe applications…"
            }
        } else if command.contains("LaunchAgents") || command.contains("LaunchDaemons") {
            return "Removing launch services…"
        } else if command.contains("security") {
            return "Cleaning keychain entries…"
        } else if command.contains("AdobeGenuineClient") || command.contains("AdobeGCClient") {
            return "Removing Adobe Genuine Service…"
        } else if command.contains("hosts") {
            return "Cleaning hosts entries…"
        } else if command.contains("kill") {
            return "Stopping Adobe processes…"
        } else if command.contains("receipts") {
            return "Cleaning installer receipts…"
        } else {
            return "Cleaning remaining files…"
        }
    }
}
