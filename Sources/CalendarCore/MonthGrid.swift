import Foundation

extension Calendar {
    /// A Gregorian calendar whose weeks start on Monday, whatever the system setting is.
    public static func mondayFirst(locale: Locale = .current, timeZone: TimeZone = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = timeZone
        calendar.firstWeekday = 2
        return calendar
    }
}

/// The days shown for one month: always six Monday-first weeks, so the layout never changes height.
public struct MonthGrid: Equatable, Sendable {
    public struct Day: Identifiable, Equatable, Sendable {
        public let date: Date
        public let number: Int
        public let isInMonth: Bool
        public let isToday: Bool
        public let isWeekend: Bool

        public var id: Date { date }
    }

    public static let weekCount = 6

    public let weeks: [[Day]]

    public init(containing date: Date, today: Date, calendar: Calendar) {
        let monthStart = calendar.dateInterval(of: .month, for: date)!.start
        let weekday = calendar.component(.weekday, from: monthStart)
        let leadingDays = (weekday - calendar.firstWeekday + 7) % 7

        weeks = (0..<Self.weekCount).map { week in
            (0..<7).map { column in
                let offset = week * 7 + column - leadingDays
                let day = calendar.date(byAdding: .day, value: offset, to: monthStart)!
                return Day(
                    date: day,
                    number: calendar.component(.day, from: day),
                    isInMonth: calendar.isDate(day, equalTo: monthStart, toGranularity: .month),
                    isToday: calendar.isDate(day, inSameDayAs: today),
                    isWeekend: calendar.isDateInWeekend(day)
                )
            }
        }
    }

    /// Short weekday names in column order, starting with Monday.
    public static func weekdaySymbols(calendar: Calendar) -> [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }
}
