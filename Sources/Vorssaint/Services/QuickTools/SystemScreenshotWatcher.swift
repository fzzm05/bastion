// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation
import UniformTypeIdentifiers

/// Notices the screenshots macOS itself saves (⌘⇧3, ⌘⇧4, ⌘⇧5 and the
/// Screenshot app), so they reach the island as this app's own captures do.
/// macOS marks each one with kMDItemIsScreenCapture, wherever it saves them,
/// so a Spotlight query finds them without knowing the chosen folder.
/// Captures copied only to the clipboard leave no file and are not seen.
final class SystemScreenshotWatcher {
    static let shared = SystemScreenshotWatcher()

    /// Called on the main thread with each new screenshot file.
    var onScreenshot: ((URL) -> Void)?

    private var query: NSMetadataQuery?
    private var observers: [NSObjectProtocol] = []
    private var seen: Set<String> = []
    private static let ownLock = NSLock()
    /// This app marks its own saved captures the same way, and those already
    /// went to the island when they were taken.
    private static var ownPaths: [String: Date] = [:]

    private init() {}

    static func noteOwnCapture(_ url: URL) {
        ownLock.lock()
        defer { ownLock.unlock() }
        let now = Date()
        ownPaths = ownPaths.filter { now.timeIntervalSince($0.value) < 120 }
        ownPaths[url.standardizedFileURL.path] = now
    }

    private static func isOwnCapture(_ path: String) -> Bool {
        ownLock.lock()
        defer { ownLock.unlock() }
        return ownPaths[path] != nil
    }

    func start() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.start() }
            return
        }
        guard query == nil else { return }
        let query = NSMetadataQuery()
        // Only screenshots taken from now on: older ones must not reappear
        // when the app launches.
        query.predicate = NSPredicate(format: "kMDItemIsScreenCapture == 1 AND kMDItemFSCreationDate >= %@",
                                      Date() as NSDate)
        query.searchScopes = [NSMetadataQueryLocalComputerScope]
        query.notificationBatchingInterval = 0.2
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: .NSMetadataQueryDidFinishGathering, object: query,
                               queue: .main) { [weak self] _ in self?.absorbResults(announce: false) },
            center.addObserver(forName: .NSMetadataQueryDidUpdate, object: query,
                               queue: .main) { [weak self] _ in self?.absorbResults(announce: true) },
        ]
        self.query = query
        query.start()
    }

    func stop() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.stop() }
            return
        }
        query?.stop()
        query = nil
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        seen = []
    }

    private func absorbResults(announce: Bool) {
        guard let query else { return }
        query.disableUpdates()
        defer { query.enableUpdates() }
        var fresh: [URL] = []
        for index in 0..<query.resultCount {
            guard let item = query.result(at: index) as? NSMetadataItem,
                  let path = item.value(forAttribute: NSMetadataItemPathKey) as? String,
                  seen.insert(path).inserted else { continue }
            let url = URL(fileURLWithPath: path).standardizedFileURL
            guard !Self.isOwnCapture(url.path),
                  !url.lastPathComponent.hasPrefix("."),
                  UTType(filenameExtension: url.pathExtension)?.conforms(to: .image) == true,
                  FileManager.default.isReadableFile(atPath: url.path) else { continue }
            fresh.append(url)
        }
        guard announce, let latest = fresh.last else { return }
        // A burst (several displays in one ⌘⇧3) shows only the last picture,
        // as one capture replaces another's preview anyway.
        onScreenshot?(latest)
    }
}
