// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit

/// A video being watched is already on screen with its own sound, so the
/// closed island leaves it out: no title, thumbnail or bars beside the
/// camera, and no notice when the next one starts. The open player still
/// reaches it.
///
/// Now Playing does not say whether a reading is a video, so the player
/// decides. A video app always plays video. A browser plays video unless
/// the page names an album, as music sites such as YouTube Music, Spotify
/// and Apple Music do and YouTube itself does not.
enum NotchVideoPlayback {
    static let videoPlayers: Set<String> = [
        "com.apple.TV", "com.apple.QuickTimePlayerX", "com.colliderli.iina", "org.videolan.vlc",
        "com.firecore.infuse", "io.mpv", "com.plexapp.plexmediaplayer", "tv.plex.desktop",
        "com.movist.MovistPro", "com.elmedia.player", "com.netflix.Netflix",
    ]

    static func isEnabled(in defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: DefaultsKey.notchHideVideoPlayback)
    }

    /// Whether `track`, from the player with these identifiers, is a video.
    static func isVideo(album: String?, bundleIdentifiers: [String], isBrowser: (String) -> Bool) -> Bool {
        if bundleIdentifiers.contains(where: videoPlayers.contains) { return true }
        guard bundleIdentifiers.contains(where: { $0.hasPrefix("com.apple.WebKit") || isBrowser($0) }) else { return false }
        return album?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
    }

    /// Whether the closed island leaves `playback` out.
    static func hides(_ playback: NotchPlayback?, defaults: UserDefaults = .standard) -> Bool {
        guard let playback, isEnabled(in: defaults) else { return false }
        let track = playback.track
        // The reading can name a helper, so the app behind its pid counts too.
        let owner = track.appPID.flatMap { NSRunningApplication(processIdentifier: $0)?.bundleIdentifier }
        let identifiers = [track.appBundleIdentifier, owner].compactMap { $0 }
        return isVideo(album: track.album, bundleIdentifiers: identifiers, isBrowser: isBrowser)
    }

    /// Apps that open web pages, read once: installing a browser while the
    /// app runs is rare, and its videos show until the next launch.
    private static let browsers: Set<String> = {
        guard let page = URL(string: "https://example.com") else { return [] }
        let apps = NSWorkspace.shared.urlsForApplications(toOpen: page)
        return Set(apps.compactMap { Bundle(url: $0)?.bundleIdentifier })
    }()

    private static func isBrowser(_ bundleIdentifier: String) -> Bool {
        browsers.contains(bundleIdentifier)
    }
}
