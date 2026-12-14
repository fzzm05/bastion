// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct PanelRecentCapturesView: View {
    var onClose: () -> Void

    var body: some View {
        RecentCapturesView(onClose: onClose)
        .onAppear {
            PanelInteractionState.shared.viewKeepsPopoverOpen = true
        }
        .onDisappear { PanelInteractionState.shared.viewKeepsPopoverOpen = false }
    }
}

/// The same history surface is used by the menu panel and by the floating
/// palette opened from editors and the Command Bar.
struct RecentCapturesView: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var history = RecentCaptureService.shared
    @Environment(\.notchPresentation) private var inNotch
    @State private var confirmingClear = false

    var onClose: (() -> Void)?
    /// Inside the island the list becomes a rail of cards that fill this
    /// area and continue sideways.
    var notchSize: CGSize? = nil

    private var text: RecentCaptureStrings {
        FeatureStrings.recentCaptures(l10n.language)
    }

    private var visibleEntries: [RecentCaptureEntry] { Self.visible(history.entries) }

    static func visible(_ entries: [RecentCaptureEntry]) -> [RecentCaptureEntry] {
        entries.filter { entry in
            entry.kind == .screenshot
                ? AppFeature.screenshot.isAvailable
                : AppFeature.screenRecorder.isAvailable
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if notchSize == nil { header }
            content
        }
        .onAppear { history.reload() }
        .confirmationDialog(text.clear,
                            isPresented: $confirmingClear,
                            titleVisibility: .visible) {
            Button(text.clear, role: .destructive) {
                history.clear()
            }
            Button(l10n.s.uninstallerCancel, role: .cancel) {}
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Label(text.title, systemImage: "clock.arrow.circlepath")
                .font(.system(size: 12, weight: .semibold))
            Spacer()
            Button {
                if inNotch { Self.confirmClearAboveIsland() } else { confirmingClear = true }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            .help(text.clear)
            .accessibilityLabel(text.clear)
            .disabled(visibleEntries.isEmpty)
            if let onClose {
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .help(l10n.s.uninstallerCancel)
                .accessibilityLabel(l10n.s.uninstallerCancel)
            }
        }
    }

    /// The dialog would hang from the island as a sheet; there it asks on its own.
    static func confirmClearAboveIsland() {
        DispatchQueue.main.async {
            let l10n = L10n.shared
            let text = FeatureStrings.recentCaptures(l10n.language)
            guard NSAlert.confirmAboveIsland(text.clear, message: "", action: text.clear, destructive: true,
                                             cancel: l10n.s.uninstallerCancel) else { return }
            RecentCaptureService.shared.clear()
        }
    }

    @ViewBuilder
    private var content: some View {
        if visibleEntries.isEmpty {
            Text(text.empty)
                .font(.system(size: 10.5))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: notchSize == nil ? 92 : nil)
                .frame(maxHeight: notchSize == nil ? nil : .infinity)
                .panelCard()
        } else if let notchSize {
            let rows = NotchLayout.railRows(count: visibleEntries.count,
                                            perRow: NotchLayout.railCapacity(width: notchSize.width,
                                                                             itemWidth: Self.notchCardWidth, spacing: 6),
                                            rowHeight: 132, spacing: 8, height: notchSize.height)
            let cardHeight = (notchSize.height - CGFloat(rows - 1) * 8) / CGFloat(rows)
            NotchRail(items: visibleEntries, rows: rows, itemWidth: Self.notchCardWidth, width: notchSize.width,
                      leastSpacing: 6) { entry in
                notchCard(entry).frame(height: cardHeight)
            }
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 7) {
                    ForEach(visibleEntries) { entry in
                        row(entry)
                    }
                }
            }
            .frame(maxHeight: 300)
        }
    }

    /// Narrow enough that two cards share a typical island instead of one
    /// being cut off at the edge.
    private static let notchCardWidth: CGFloat = 200

    /// In the island the card fills its whole cell: the preview takes the
    /// height the island gives, with the details and actions in one row below.
    private func notchCard(_ entry: RecentCaptureEntry) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            preview(entry, fill: true)
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.kind == .recording ? (entry.recordingURL?.lastPathComponent ?? text.recording)
                                                  : text.screenshot)
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(entry.createdAt, style: .relative)
                        .font(.system(size: 9.5))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(-1)
                actions(entry)
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .panelCard(padded: false)
    }

    private func actions(_ entry: RecentCaptureEntry) -> some View {
        HStack(spacing: 6) {
            Button(entry.kind == .screenshot ? text.restore : text.open) {
                history.open(entry)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.mini)
            .fixedSize()
            Button {
                history.remove(entry)
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 10, weight: .semibold))
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            .fixedSize()
            .help(text.remove)
            .accessibilityLabel(text.remove)
        }
    }

    private func row(_ entry: RecentCaptureEntry) -> some View {
        HStack(spacing: 10) {
            preview(entry)
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.kind == .screenshot ? text.screenshot : text.recording)
                    .font(.system(size: 11.5, weight: .semibold))
                if entry.kind == .recording, let name = entry.recordingURL?.lastPathComponent {
                    Text(name)
                        .font(.system(size: 9.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Text(entry.createdAt, style: .relative)
                    .font(.system(size: 9.5))
                    .foregroundStyle(.tertiary)
                actions(entry)
            }
            Spacer(minLength: 0)
        }
        .panelCard()
    }

    @ViewBuilder
    private func preview(_ entry: RecentCaptureEntry, fill: Bool = false) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.black.opacity(0.13))
            if let image = history.thumbnail(for: entry) {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else {
                Image(systemName: entry.kind == .screenshot ? "photo" : (entry.audioOnly == true ? "waveform" : "film"))
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(width: fill ? nil : 104, height: fill ? nil : 68)
        .frame(maxWidth: fill ? .infinity : nil, maxHeight: fill ? .infinity : nil)
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
        )
    }
}

/// Borderless palette content. Its compact fixed width keeps the same list
/// readable over either editor without covering the work area.
struct RecentCapturesWindowView: View {
    var onClose: () -> Void

    var body: some View {
        RecentCapturesView(onClose: onClose)
            .padding(14)
            .frame(width: 440)
            .background(HUDBackdrop(cornerRadius: 18, contrast: .high))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
