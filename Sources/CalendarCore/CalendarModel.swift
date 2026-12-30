import Foundation
import Observation

/// Tracks today's date and the month on display.
@MainActor
@Observable
public final class CalendarModel {
    public private(set) var calendar: Calendar
    public private(set) var today: Date
    /// The first day of the month on display.
    public private(set) var month: Date

    public init(now: Date = .now, calendar: Calendar = .mondayFirst()) {
        self.calendar = calendar
        today = now
        month = calendar.dateInterval(of: .month, for: now)!.start
    }

    public var grid: MonthGrid { MonthGrid(containing: month, today: today, calendar: calendar) }
    public var weekdaySymbols: [String] { MonthGrid.weekdaySymbols(calendar: calendar) }
    public var todayNumber: Int { calendar.component(.day, from: today) }
    public var isShowingToday: Bool { calendar.isDate(month, equalTo: today, toGranularity: .month) }

    /// For example "December 2026", in the order the locale uses.
    public var title: String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale
        formatter.setLocalizedDateFormatFromTemplate("LLLLyyyy")
        return formatter.string(from: month)
    }

    public func fullDescription(of date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = calendar.locale
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }

    public func moveMonths(by value: Int) {
        month = calendar.date(byAdding: .month, value: value, to: month)!
    }

    public func moveYears(by value: Int) {
        month = calendar.date(byAdding: .year, value: value, to: month)!
    }

    public func showToday() {
        month = calendar.dateInterval(of: .month, for: today)!.start
    }

    /// Call when the day, time zone or locale may have changed. Stays on the month being viewed,
    /// unless that was the current month, in which case it follows today.
    public func refresh(now: Date = .now, calendar newCalendar: Calendar = .mondayFirst()) {
        let wasShowingToday = isShowingToday
        let shown = calendar.dateComponents([.era, .year, .month], from: month)
        calendar = newCalendar
        today = now
        if wasShowingToday {
            showToday()
        } else {
            month = calendar.date(from: shown)!
        }
    }
}
