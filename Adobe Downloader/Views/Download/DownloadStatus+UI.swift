import SwiftUI

extension DownloadStatus.PrepareInfo.PrepareStage {
    var title: String {
        switch self {
        case .initializing:      return "Initializing"
        case .creatingInstaller: return "Create installer"
        case .signingApp:        return "Sign app"
        case .fetchingInfo:      return "Fetch manifest"
        }
    }
}

extension DownloadStatus.PauseInfo.PauseReason {
    var localizedText: String {
        switch self {
        case .userRequested: return "Paused by user"
        case .networkIssue:  return "Network outage"
        case .systemSleep:   return "System sleep"
        case .other(let reason):
            if reason.isEmpty { return "Other reasons" }
            return reason
        }
    }
}

extension DownloadStatus {
    var compactDescription: String {
        switch self {
        case .waiting:
            return "Waiting"
        case .preparing(let info):
            return "Preparing · \(info.stage.title)"
        case .downloading:
            return "Downloading"
        case .paused(let info):
            return info.reason.localizedText
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        case .retrying(let info):
            return "Retry \(info.attempt)/\(info.maxAttempts)"
        }
    }

    var pauseReasonText: String? {
        if case .paused(let info) = self {
            return info.reason.localizedText
        }
        return nil
    }

    var isActiveBroad: Bool {
        switch self {
        case .downloading, .preparing, .waiting, .retrying: return true
        default: return false
        }
    }
}

extension DownloadStatus {
    var badgeColor: Color {
        switch self {
        case .downloading: return .blue
        case .preparing:   return .purple.opacity(0.8)
        case .completed:   return .green.opacity(0.8)
        case .failed:      return .red.opacity(0.8)
        case .paused:      return .orange.opacity(0.8)
        case .waiting:     return .gray.opacity(0.8)
        case .retrying:    return .yellow.opacity(0.8)
        }
    }

    var statusIcon: String {
        switch self {
        case .downloading: return "arrow.down.circle.fill"
        case .preparing:   return "gear.circle.fill"
        case .completed:   return "checkmark.circle.fill"
        case .failed:      return "xmark.circle.fill"
        case .paused:      return "pause.circle.fill"
        case .waiting:     return "clock.circle.fill"
        case .retrying:    return "arrow.clockwise.circle.fill"
        }
    }

    var progressBarColor: Color {
        switch self {
        case .downloading: return .blue
        case .paused:      return .orange
        default:           return .blue
        }
    }
}

enum TaskAction {
    case pause
    case resume
    case cancel
    case retry
    case remove
    case install

    var needsConfirmation: Bool {
        switch self {
        case .cancel, .remove: return true
        default: return false
        }
    }

    var confirmTitle: String {
        switch self {
        case .cancel: return "Confirm Cancellation"
        case .remove: return "Confirm Delete"
        default: return ""
        }
    }

    func confirmMessage(for taskName: String) -> String {
        switch self {
        case .cancel: return "Are you sure you want to cancel the download for \(taskName)?"
        case .remove: return "Are you sure you want to remove task \(taskName)?"
        default: return ""
        }
    }

    var buttonLabel: String {
        switch self {
        case .pause:   return "Pause"
        case .resume:  return "Continue"
        case .cancel:  return "Cancel"
        case .retry:   return "Retry"
        case .remove:  return "Remove"
        case .install: return "Install"
        }
    }

    var buttonIcon: String {
        switch self {
        case .pause:   return "pause.fill"
        case .resume:  return "play.fill"
        case .cancel:  return "xmark"
        case .retry:   return "arrow.clockwise"
        case .remove:  return "trash"
        case .install: return "tray.and.arrow.down"
        }
    }

    var buttonColor: Color {
        switch self {
        case .pause:   return .orange
        case .resume:  return .blue
        case .cancel:  return .red
        case .retry:   return .blue
        case .remove:  return .red
        case .install: return .green
        }
    }
}
