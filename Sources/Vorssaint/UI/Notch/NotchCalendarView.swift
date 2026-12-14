// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI
import EventKit

struct NotchCalendarView: View {
    let size: CGSize
    @Environment(\.notchSettingsPreview) private var preview
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var calendar = NotchCalendarService.shared
    @ObservedObject private var permissions = Permissions.shared
    @AppStorage(DefaultsKey.notchCalendarCountdown) private var countdownForEvery = false
    @AppStorage(DefaultsKey.notchCalendarLayout) private var layoutRaw = NotchCalendarLayout.automatic.rawValue
    private var layout: NotchCalendarLayout { NotchCalendarLayout(rawValue: layoutRaw) ?? .automatic }
    private var viewText: NotchCalendarViewStrings { .forLanguage(l10n.language) }
    /// The month grid sits beside the agenda when the island is large enough
    /// and the chosen view allows a month at all.
    private var sideBySideMonth: Bool { showsMonth && (layout == .automatic || layout == .month) }
    /// The title opens the month grid only where a month can be shown.
    private var titleTogglesMonth: Bool { !sideBySideMonth && (layout == .automatic || layout == .month) }
    @Environment(\.notchBand) private var band
    /// The day the month grid or the week strip is built around.
    @State private var focus = Date()
    @State private var selectedDay: Date?
    /// The strip's month grid, in place of the strip and the cards.
    @State private var showingMonth = false
    private var text: NotchCalendarStrings { FeatureStrings.notchCalendar(l10n.language) }
    /// A month grid needs six rows beside an agenda; anything shorter shows
    /// the week as a strip above a vertical agenda.
    private var showsMonth: Bool { size.height >= 300 && size.width >= 420 }

    var body: some View {
        Group {
            if permissions.calendarAccess == .fullAccess {
                TimelineView(.everyMinute) { context in
                    Group {
                        if layout == .day {
                            agenda(now: context.date)
                        } else if sideBySideMonth {
                            HStack(alignment: .top, spacing: 16) {
                                ScrollView { monthView(now: context.date) }
                                    .scrollIndicators(.automatic)
                                    .frame(width: 196)
                                Rectangle().fill(.white.opacity(0.12)).frame(width: 1)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 12) {
                                    agendaHeader
                                    agenda(now: context.date)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            }
                        } else if showingMonth && layout != .week {
                            monthGrid(now: context.date)
                        } else {
                            VStack(spacing: NotchLayout.rowSpacing) {
                                weekStrip(now: context.date)
                                agenda(now: context.date)
                            }
                        }
                    }
                    .onChange(of: Calendar.current.startOfDay(for: context.date)) { _, _ in
                        if selectedDay == nil { focus = context.date }
                    }
                }
                // The month's name and the way through it head the page from
                // the island's top row, the same in all three layouts.
                .notchBand { monthTitle } trailing: { navigation }
            } else if permissions.calendarAccess == nil {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                permissionCard
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // Day and month names follow the app's language; the order of the
        // date and the 12/24-hour clock follow the user's region.
        .environment(\.locale, l10n.language.formattingLocale())
        .onAppear {
            if ownsMonth { calendar.showMonth(focus) }
            applyLayout()
        }
        .onChange(of: layoutRaw) { _, _ in applyLayout() }
        .onChange(of: focus) { previous, date in
            // A month read already covers every week of that month, so
            // moving the strip within it keeps the loaded events.
            if !Calendar.current.isDate(previous, equalTo: date, toGranularity: .month) { calendar.showMonth(date) }
        }
        // Escape returns from the month grid to the strip before the island closes.
        .onChange(of: showingMonth && !showsMonth) { _, showing in
            guard !preview else { return }
            NotchService.shared.setPageLayer(.calendar, close: showing ? { showingMonth = false } : nil)
        }
        .onDisappear {
            if ownsMonth { calendar.showMonth(nil) }
            if !preview { NotchService.shared.setPageLayer(.calendar, close: nil); calendar.revealing = nil }
        }
    }

    /// The month the service reads belongs to the island's own page; a preview
    /// in Settings borrows it only while the island shows another page.
    private var ownsMonth: Bool {
        !preview || !(NotchService.shared.expanded && NotchService.shared.selected == .calendar)
    }

    private func monthView(now: Date) -> some View {
        NotchCalendarMonthView(month: focus, selectedDay: selectedDay, now: now, height: size.height,
                               events: calendar.events, text: text, select: select)
    }

    private func weekStrip(now: Date) -> some View {
        NotchCalendarWeekStrip(focus: focus, selectedDay: selectedDay, now: now,
                               events: calendar.events, text: text, select: select) {
            selectedDay = nil
            focus = now
        }
    }

    /// Picking a day lands back on the strip with that day.
    private func monthGrid(now: Date) -> some View {
        NotchCalendarMonthGrid(month: focus, selectedDay: selectedDay, now: now, height: size.height,
                               events: calendar.events, text: text) { date in
            select(date)
            showingMonth = false
        }
    }

    /// The month the page shows, named in the language's own words: in full
    /// where the row has room, abbreviated where the camera leaves less. Over
    /// the week strip it opens the month grid, and over that grid it closes it.
    private var monthTitle: some View {
        let title = ViewThatFits(in: .horizontal) {
            Text(focus, format: .dateTime.month(.wide).year())
            Text(focus, format: .dateTime.month(.abbreviated).year())
        }
        .font(.system(size: 13, weight: .semibold))
        .lineLimit(1)
        // The row is drawn by the island, outside this page's own locale.
        .environment(\.locale, l10n.language.formattingLocale())
        return Group {
            if layout == .day {
                ViewThatFits(in: .horizontal) {
                    Text(focus, format: .dateTime.weekday(.wide).day().month(.wide))
                    Text(focus, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                }
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .environment(\.locale, l10n.language.formattingLocale())
                .accessibilityAddTraits(.isHeader)
            } else if !titleTogglesMonth {
                title.accessibilityAddTraits(.isHeader)
            } else {
                Button { showingMonth.toggle() } label: {
                    title
                        .padding(.horizontal, 7)
                        .frame(height: 28)
                        .background(.white.opacity(showingMonth ? 0.12 : 0),
                                    in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(NotchButtonStyle(cornerRadius: 9))
                .help(text.month)
                .accessibilityHint(text.month)
                .accessibilityAddTraits(showingMonth ? .isSelected : [])
            }
        }
    }

    /// Calendar itself follows the arrows where the row has room for four
    /// buttons, the last one apart; the island's own update or pin give way
    /// to it. Elsewhere an empty agenda offers it, and every appointment card
    /// opens it as well.
    private var rowOpensCalendar: Bool { !band.besideCamera || band.side >= 28 * 4 + 6 }

    /// The arrows step by week over the strip and by month over a grid,
    /// around the way back to today, as Calendar's own toolbar does.
    private var navigation: some View {
        let byDay = layout == .day
        let byWeek = !byDay && !sideBySideMonth && !(showingMonth && layout != .week)
        return HStack(spacing: 6) {
            HStack(spacing: 0) {
                NotchIconButton(symbol: "chevron.left",
                                title: byDay ? viewText.previousDay : byWeek ? text.previousWeek : text.previousMonth) {
                    byDay ? moveDay(-1) : byWeek ? moveWeek(-1) : moveMonth(-1)
                }
                NotchIconButton(symbol: "circle.circle", title: text.today) {
                    today(now: Date())
                    showingMonth = layout == .month && !showsMonth ? showingMonth : false
                }
                NotchIconButton(symbol: "chevron.right",
                                title: byDay ? viewText.nextDay : byWeek ? text.nextWeek : text.nextMonth) {
                    byDay ? moveDay(1) : byWeek ? moveWeek(1) : moveMonth(1)
                }
            }
            if rowOpensCalendar {
                NotchIconButton(symbol: "arrow.up.forward.app", title: text.openCalendar) { openCalendar() }
            }
        }
    }

    private func moveDay(_ offset: Int) {
        let base = selectedDay ?? Calendar.current.startOfDay(for: focus)
        guard let date = Calendar.current.date(byAdding: .day, value: offset, to: base) else { return }
        selectedDay = Calendar.current.startOfDay(for: date)
        focus = date
    }

    /// Day view always has a day; month view starts on its grid; week view
    /// never shows the grid.
    private func applyLayout() {
        switch layout {
        case .day:
            if selectedDay == nil { selectedDay = Calendar.current.startOfDay(for: Date()) }
            showingMonth = false
        case .week:
            showingMonth = false
        case .month:
            showingMonth = true
        case .automatic:
            break
        }
    }

    private func moveWeek(_ offset: Int) {
        guard let date = Calendar.current.date(byAdding: .day, value: offset * 7, to: focus) else { return }
        selectedDay = Calendar.current.startOfDay(for: date)
        focus = date
    }

    private func moveMonth(_ offset: Int) {
        guard let start = Calendar.current.dateInterval(of: .month, for: focus)?.start,
              let date = Calendar.current.date(byAdding: .month, value: offset, to: start) else { return }
        selectedDay = date
        focus = date
    }

    private func select(_ date: Date) {
        selectedDay = date
        focus = date
    }

    private func today(now: Date) {
        selectedDay = Calendar.current.startOfDay(for: now)
        focus = now
    }

    private var agendaHeader: some View {
        HStack(spacing: 6) {
            Group {
                if let selectedDay {
                    Text(selectedDay, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                } else {
                    Text(text.week)
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            if selectedDay != nil {
                NotchIconButton(symbol: "calendar.badge.clock", title: text.week) {
                    selectedDay = nil
                    focus = Date()
                }
            }
        }
        .frame(minHeight: 32)
    }

    private struct DayGroup {
        let day: Date
        let events: [NotchCalendarEvent]
    }

    private func groups(now: Date) -> [DayGroup] {
        let days = selectedDay.map { [$0] } ?? (0..<7).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: Calendar.current.startOfDay(for: now))
        }
        let events = selectedDay == nil ? NotchCalendarSupport.upcoming(calendar.events, now: now) : calendar.events
        return days.map { DayGroup(day: $0, events: NotchCalendarSupport.events(events, on: $0)) }
            .filter { !$0.events.isEmpty }
    }

    /// Scrolls once to the countdown's event opened from the closed island,
    /// after the reload that opening the page starts has finished.
    private func agenda(now: Date) -> some View {
        ScrollViewReader { proxy in
            ScrollView { appointmentList(now: now) }
                .scrollIndicators(.automatic)
                .id(selectedDay)
                .onChange(of: calendar.loading ? nil : calendar.revealing, initial: true) { _, target in
                    guard !preview, let target else { return }
                    DispatchQueue.main.async {
                        guard !calendar.loading, calendar.revealing == target else { return }
                        calendar.revealing = nil
                        proxy.scrollTo(target, anchor: .center)
                    }
                }
        }
    }

    @ViewBuilder private func appointmentList(now: Date) -> some View {
        let groups = groups(now: now)
        let next = NotchCalendarSupport.next(calendar.events, now: now)
        if calendar.loading {
            ProgressView().controlSize(.small)
                .frame(maxWidth: .infinity, minHeight: 72)
        } else if groups.isEmpty {
            emptyAgenda.frame(maxWidth: .infinity, minHeight: 72)
        } else {
            LazyVStack(alignment: .leading, spacing: 14) {
                ForEach(groups, id: \.day) { group in
                    VStack(alignment: .leading, spacing: 7) {
                        if selectedDay == nil { dayLabel(group.day, now: now) }
                        ForEach(group.events) { event in
                            NotchCalendarEventRow(event: event, day: group.day, now: now,
                                                  isNext: event.id == next?.id, text: text,
                                                  countdown: countdownChoice(event, now: now),
                                                  choose: { calendar.setCountdown($0, for: event) },
                                                  join: event.meetingURL == nil ? nil : { joinMeeting(event) }) {
                                openCalendar(showing: event)
                            }
                            .id(event.id)
                        }
                    }
                }
            }
            .padding(.bottom, 2)
        }
    }

    /// Whether a timed event yet to start counts down on its own, or nil when
    /// its menu has nothing to offer: the countdown for every event covers it.
    private func countdownChoice(_ event: NotchCalendarEvent, now: Date) -> Bool? {
        guard !countdownForEvery, !event.allDay, event.start > now, !event.countdownKey.isEmpty else { return nil }
        return calendar.isChosen(event)
    }

    private func dayLabel(_ day: Date, now: Date) -> some View {
        NotchCalendarDayLabel(day: day, now: now, text: text)
    }

    private var emptyAgenda: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar.badge.checkmark")
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(.white.opacity(0.45))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(selectedDay == nil ? text.empty : text.emptyDay)
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
                // With no card to open it from and no room for it in the row.
                if !rowOpensCalendar {
                    NotchPillButton(title: text.openCalendar) { openCalendar() }
                }
            }
        }
        .padding(.horizontal, 12)
    }

    private var permissionCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "calendar.badge.clock").font(.system(size: 28))
            Text(permissions.calendarAccess == .denied || permissions.calendarAccess == .restricted
                 ? text.denied : text.permission)
                .font(.callout).foregroundStyle(.white.opacity(0.7)).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                if permissions.calendarAccess == .denied || permissions.calendarAccess == .restricted {
                    Button(text.settings) { permissions.openCalendarSettings() }
                } else {
                    Button(text.allow) {
                        NotchService.shared.open(.calendar)
                        permissions.requestCalendar()
                    }
                    .disabled(permissions.requestingCalendar)
                }
                if permissions.requestingCalendar { ProgressView().controlSize(.small) }
            }
            if permissions.calendarRequestFailed {
                Text(text.requestFailed).font(.caption).foregroundStyle(.orange)
            }
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 12)
    }

    /// Calendar itself gets the link: another app claiming the `ical` scheme
    /// would not know EventKit's identifiers.
    private func openCalendar(showing event: NotchCalendarEvent? = nil) {
        guard let application = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal") else { return }
        let configuration = NSWorkspace.OpenConfiguration()
        if let url = event.flatMap({ NotchCalendarSupport.eventURL($0) }) {
            NSWorkspace.shared.open([url], withApplicationAt: application, configuration: configuration)
        } else {
            NSWorkspace.shared.openApplication(at: application, configuration: configuration)
        }
    }

    private func joinMeeting(_ event: NotchCalendarEvent) {
        guard let url = event.meetingURL else { return }
        NSWorkspace.shared.open(url)
    }
}

private struct NotchCalendarDayLabel: View {
    let day: Date
    let now: Date
    let text: NotchCalendarStrings

    var body: some View {
        HStack(spacing: 5) {
            if Calendar.current.isDate(day, inSameDayAs: now) {
                Text(text.today).foregroundStyle(.white)
            } else {
                Text(day, format: .dateTime.weekday(.abbreviated))
            }
            Text(day, format: .dateTime.day().month(.abbreviated))
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(.white.opacity(0.5))
        .lineLimit(1)
    }
}

private struct NotchCalendarEventRow: View {
    let event: NotchCalendarEvent
    let day: Date
    let now: Date
    let isNext: Bool
    let text: NotchCalendarStrings
    /// Whether the event counts down on its own; nil when it cannot.
    let countdown: Bool?
    let choose: (Bool) -> Void
    /// Opens a Teams, Zoom or Google Meet link from the event's menu.
    var join: (() -> Void)? = nil
    let open: () -> Void
    @Environment(\.colorSchemeContrast) private var contrast

    private var ongoing: Bool { !event.allDay && event.start <= now && event.end > now }
    private var ended: Bool { event.end <= now }

    var body: some View {
        Button(action: open) { card }
            .buttonStyle(NotchButtonStyle(cornerRadius: 11, lifts: false))
            .help(text.openCalendar)
            .accessibilityHint(text.openCalendar)
            .modifier(NotchCalendarEventMenu(chosen: countdown, text: text, choose: choose, join: join,
                                             openInCalendar: open))
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 4) {
            if ongoing || isNext {
                Text(ongoing ? text.ongoing : text.next)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(ongoing ? .mint : .white.opacity(0.7))
                    .lineLimit(1)
            }
            Text(event.title.isEmpty ? text.untitled : event.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(ended ? 0.65 : 1))
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Group {
                    if event.allDay {
                        Text(text.allDay)
                    } else if Calendar.current.isDate(event.start, inSameDayAs: day)
                                && Calendar.current.isDate(event.end.addingTimeInterval(-1), inSameDayAs: day) {
                        Text(event.start, format: .dateTime.hour().minute())
                            + Text(" · ") + Text(event.end, format: .dateTime.hour().minute())
                    } else {
                        Text(event.start, format: .dateTime.day().month(.abbreviated).hour().minute())
                            + Text(" → ") + Text(event.end, format: .dateTime.day().month(.abbreviated).hour().minute())
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                // The mark of an event chosen to count down on its own.
                if countdown == true {
                    Image(systemName: "timer")
                        .accessibilityLabel(text.countdown)
                }
                if join != nil {
                    Image(systemName: "video")
                        .accessibilityLabel(text.joinMeeting)
                }
            }
            .font(.system(size: 11)).monospacedDigit()
            .foregroundStyle(.white.opacity(0.75))
            Text(event.calendar)
                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.5)).lineLimit(1)
            if !event.location.isEmpty {
                Label(event.location, systemImage: "mappin")
                    .font(.system(size: 10)).foregroundStyle(.white.opacity(0.6)).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 12)
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2).fill(event.color.color)
                .frame(width: 3)
                .accessibilityHidden(true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(event.color.color.opacity(ongoing ? 0.2 : 0.1),
                    in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(.white.opacity(contrast == .increased ? 0.5 : ongoing ? 0.16 : 0.05), lineWidth: 0.75)
        }
        .clipped()
    }
}

/// Join first when a meeting link exists, then Open Calendar, then Add/Remove
/// Countdown when that choice is available, then the island's own Explore /
/// Keep Open / Settings. Join is additive, never a replacement for those.
private struct NotchCalendarEventMenu: ViewModifier {
    let chosen: Bool?
    let text: NotchCalendarStrings
    let choose: (Bool) -> Void
    let join: (() -> Void)?
    let openInCalendar: () -> Void

    @ViewBuilder func body(content: Content) -> some View {
        if join == nil, chosen == nil {
            content
        } else {
            content
                .contextMenu {
                    if let join {
                        Button(text.joinMeeting, action: join)
                    }
                    Button(text.openCalendar, action: openInCalendar)
                    if let chosen {
                        Button(chosen ? text.removeCountdown : text.addCountdown) { choose(!chosen) }
                    }
                    Divider()
                    NotchIslandContextMenu()
                }
                .modifier(NotchJoinAccessibilityAction(join: join, title: text.joinMeeting))
                .modifier(NotchCountdownAccessibilityAction(chosen: chosen, text: text, choose: choose))
        }
    }
}

private struct NotchJoinAccessibilityAction: ViewModifier {
    let join: (() -> Void)?
    let title: String

    @ViewBuilder func body(content: Content) -> some View {
        if let join {
            content.accessibilityAction(named: Text(title), join)
        } else {
            content
        }
    }
}

private struct NotchCountdownAccessibilityAction: ViewModifier {
    let chosen: Bool?
    let text: NotchCalendarStrings
    let choose: (Bool) -> Void

    @ViewBuilder func body(content: Content) -> some View {
        if let chosen {
            content.accessibilityAction(named: Text(chosen ? text.removeCountdown : text.addCountdown)) {
                choose(!chosen)
            }
        } else {
            content
        }
    }
}

extension NotchCalendarColor {
    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: 1) }
}

/// Bastion: the calendar page's chosen view.
enum NotchCalendarLayout: String, CaseIterable, Identifiable {
    case automatic, day, week, month
    var id: String { rawValue }

    func title(_ text: NotchCalendarViewStrings) -> String {
        switch self {
        case .automatic: return text.automatic
        case .day: return text.day
        case .week: return text.week
        case .month: return text.month
        }
    }
}

struct NotchCalendarViewStrings {
    let view, automatic, day, week, month, previousDay, nextDay, hint: String

    static func forLanguage(_ language: AppLanguage) -> NotchCalendarViewStrings {
        switch language {
        case .enUS: return .init(view: "View", automatic: "Automatic", day: "Day", week: "Week", month: "Month",
            previousDay: "Previous day", nextDay: "Next day",
            hint: "Automatic fits the island’s size: a month grid when it’s large, the week strip otherwise.")
        case .ptBR: return .init(view: "Visualização", automatic: "Automática", day: "Dia", week: "Semana", month: "Mês",
            previousDay: "Dia anterior", nextDay: "Próximo dia",
            hint: "Automática se adapta ao tamanho da ilha: grade do mês quando ela é grande, faixa da semana nos demais casos.")
        case .es: return .init(view: "Vista", automatic: "Automática", day: "Día", week: "Semana", month: "Mes",
            previousDay: "Día anterior", nextDay: "Día siguiente",
            hint: "Automática se ajusta al tamaño de la isla: cuadrícula del mes si es grande y franja semanal en otro caso.")
        case .sk: return .init(view: "Zobrazenie", automatic: "Automaticky", day: "Deň", week: "Týždeň", month: "Mesiac",
            previousDay: "Predchádzajúci deň", nextDay: "Nasledujúci deň",
            hint: "Automaticky sa prispôsobí veľkosti ostrova: mesačná mriežka, keď je veľký, inak pás týždňa.")
        case .de: return .init(view: "Ansicht", automatic: "Automatisch", day: "Tag", week: "Woche", month: "Monat",
            previousDay: "Vorheriger Tag", nextDay: "Nächster Tag",
            hint: "Automatisch passt sich der Größe der Insel an: Monatsraster, wenn sie groß ist, sonst die Wochenleiste.")
        case .fr: return .init(view: "Affichage", automatic: "Automatique", day: "Jour", week: "Semaine", month: "Mois",
            previousDay: "Jour précédent", nextDay: "Jour suivant",
            hint: "Automatique s’adapte à la taille de l’île : grille du mois si elle est grande, sinon bandeau de la semaine.")
        case .it: return .init(view: "Vista", automatic: "Automatica", day: "Giorno", week: "Settimana", month: "Mese",
            previousDay: "Giorno precedente", nextDay: "Giorno successivo",
            hint: "Automatica si adatta alle dimensioni dell’isola: griglia del mese se è grande, altrimenti la striscia della settimana.")
        case .ru: return .init(view: "Вид", automatic: "Автоматически", day: "День", week: "Неделя", month: "Месяц",
            previousDay: "Предыдущий день", nextDay: "Следующий день",
            hint: "Автоматически подстраивается под размер острова: сетка месяца, если он большой, иначе полоса недели.")
        case .tr: return .init(view: "Görünüm", automatic: "Otomatik", day: "Gün", week: "Hafta", month: "Ay",
            previousDay: "Önceki gün", nextDay: "Sonraki gün",
            hint: "Otomatik, adanın boyutuna uyar: büyükse ay ızgarası, değilse hafta şeridi.")
        case .ja: return .init(view: "表示", automatic: "自動", day: "日", week: "週", month: "月",
            previousDay: "前日", nextDay: "翌日",
            hint: "自動ではアイランドの大きさに合わせ、大きいときは月のグリッド、それ以外は週の帯を表示します。")
        case .ko: return .init(view: "보기", automatic: "자동", day: "일", week: "주", month: "월",
            previousDay: "이전 날", nextDay: "다음 날",
            hint: "자동은 아일랜드 크기에 맞춰 크면 월 격자, 그렇지 않으면 주간 띠를 보여 줍니다.")
        case .zhHans: return .init(view: "视图", automatic: "自动", day: "日", week: "周", month: "月",
            previousDay: "前一天", nextDay: "后一天",
            hint: "自动会根据灵动岛的大小调整：较大时显示月历网格，否则显示周视图条。")
        case .zhTW: return .init(view: "檢視", automatic: "自動", day: "日", week: "週", month: "月",
            previousDay: "前一天", nextDay: "後一天",
            hint: "自動會依動態島的大小調整：較大時顯示月曆格線，否則顯示週檢視列。")
        case .zhHK: return .init(view: "檢視", automatic: "自動", day: "日", week: "週", month: "月",
            previousDay: "前一日", nextDay: "後一日",
            hint: "自動會按動態島大細調整：較大時顯示月曆格線，否則顯示週檢視列。")
        case .uk: return .init(view: "Вигляд", automatic: "Автоматично", day: "День", week: "Тиждень", month: "Місяць",
            previousDay: "Попередній день", nextDay: "Наступний день",
            hint: "Автоматично підлаштовується під розмір острова: сітка місяця, якщо він великий, інакше смуга тижня.")
        }
    }
}
