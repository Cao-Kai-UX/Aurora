import SwiftUI

/// Available visual themes for the app
enum AppTheme: String, CaseIterable, Identifiable {
    case aurora    = "Aurora"
    case facePilot = "Face Pilot"
    case headGov   = "Head Gov"
    case gallery   = "Gallery"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .aurora:    return "sparkle"
        case .facePilot: return "airplane.circle"
        case .headGov:   return "building.columns.circle"
        case .gallery:   return "photo.on.rectangle.angled"
        }
    }

    var description: String {
        switch self {
        case .aurora:    return "Particle dreamscape"
        case .facePilot: return "You are the pilot"
        case .headGov:   return "Your head, your nation"
        case .gallery:   return "Things that dodge you"
        }
    }
}

/// Navigation destination within the app
enum AppDestination: Hashable {
    case main(AppTheme)
    case settings
    case tipJar
}
