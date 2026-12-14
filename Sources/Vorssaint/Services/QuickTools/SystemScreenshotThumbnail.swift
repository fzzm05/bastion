// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// macOS shows its own floating thumbnail in a screen corner after ⌘⇧3/4/5
/// and holds the file back until that thumbnail goes away. With this option
/// on, the thumbnail is turned off (the same switch as ⌘⇧5 → Options → Show
/// Floating Thumbnail), so the file lands at once and the capture goes
/// straight to the island instead. The person's own choice is saved first and
/// put back when the option, the Screenshot feature or the app goes away.
enum SystemScreenshotThumbnail {
    static let toggleTitle = "Send macOS screenshots to the island"
    static let caption = "Screenshots taken with ⇧⌘3, ⇧⌘4 or ⇧⌘5 skip the macOS corner thumbnail and go straight to the island and the shelf, ready to drag into any app. Turns off Show Floating Thumbnail in macOS while on, and puts it back when off."

    private static let domain = "com.apple.screencapture" as CFString
    private static let key = "show-thumbnail" as CFString
    /// "unset", "true" or "false": what macOS had before this app changed it.
    /// Absent while the app has not changed anything.
    private static let savedKey = "screenshotSystemThumbnailPrevious"

    static var wanted: Bool {
        AppFeature.screenshot.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.screenshotHideSystemThumbnail)
    }

    /// Brings macOS in line with the option.
    static func sync() {
        wanted ? hide() : restore()
    }

    private static func hide() {
        let defaults = UserDefaults.standard
        if defaults.string(forKey: savedKey) == nil {
            let current = CFPreferencesCopyAppValue(key, domain) as? Bool
            defaults.set(current.map { $0 ? "true" : "false" } ?? "unset", forKey: savedKey)
        }
        if CFPreferencesCopyAppValue(key, domain) as? Bool != false {
            write(kCFBooleanFalse)
        }
    }

    /// Puts back what macOS had before; does nothing if this app never changed it.
    static func restore() {
        let defaults = UserDefaults.standard
        guard let previous = defaults.string(forKey: savedKey) else { return }
        switch previous {
        case "true": write(kCFBooleanTrue)
        case "false": write(kCFBooleanFalse)
        default: write(nil)
        }
        defaults.removeObject(forKey: savedKey)
    }

    private static func write(_ value: CFPropertyList?) {
        CFPreferencesSetAppValue(key, value, domain)
        CFPreferencesAppSynchronize(domain)
    }
}
