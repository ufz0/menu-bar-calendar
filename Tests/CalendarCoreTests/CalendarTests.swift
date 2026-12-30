import Foundation
import Testing
@testable import CalendarCore

private func calendar(_ zone: String = "Europe/Vienna", locale: String = "en_US") -> Calendar {
    .mondayFirst(locale: Locale(identifier: locale), timeZone: TimeZone(identifier: zone)!)
}

private func date(_ year: Int, _ month: Int, _ day: Int, in calendar: Calendar) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
}

@Test func weekStartsOnMondayEvenInUSLocale() {
    #expect(MonthGrid.weekdaySymbols(calendar: calendar())
        == ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
}

@Test func everyColumnMatchesItsWeekday() {
    let calendar = calendar()
    for year in [1999, 2000, 2024, 2026, 2100] {
        for month in 1...12 {
            let day = date(year, month, 15, in: calendar)
            let grid = MonthGrid(containing: day, today: day, calendar: calendar)
            #expect(grid.weeks.count == 6)
            for week in grid.weeks {
                #expect(week.map { calendar.component(.weekday, from: $0.date) } == [2, 3, 4, 5, 6, 7, 1])
            }
            let inMonth = grid.weeks.flatMap { $0 }.filter(\.isInMonth).map(\.number)
            #expect(inMonth == Array(1...calendar.range(of: .day, in: .month, for: day)!.count))
        }
    }
}

@Test func knownMonths() {
    let calendar = calendar()
    let today = date(2026, 12, 30, in: calendar)

    // 1 December 2026 is a Tuesday, the 30th a Wednesday.
    let december = MonthGrid(containing: today, today: today, calendar: calendar)
    #expect(december.weeks[0].map(\.number) == [30, 1, 2, 3, 4, 5, 6])
    #expect(december.weeks[4][2].isToday)
    #expect(december.weeks.flatMap { $0 }.filter(\.isToday).count == 1)

    // Starts on a Monday: no leading days.
    let february = MonthGrid(containing: date(2027, 2, 1, in: calendar), today: today, calendar: calendar)
    #expect(february.weeks[0].map(\.number) == [1, 2, 3, 4, 5, 6, 7])

    // Starts on a Sunday: six leading days, and all 31 days still fit.
    let august = MonthGrid(containing: date(2027, 8, 1, in: calendar), today: today, calendar: calendar)
    #expect(august.weeks[0].map(\.number) == [26, 27, 28, 29, 30, 31, 1])
    #expect(august.weeks[5][1].number == 31)
}

@Test func daysStayConsecutiveWhereMidnightIsSkipped() {
    // Clocks in Beirut go forward at midnight, so that day starts at 01:00.
    let calendar = calendar("Asia/Beirut")
    let day = date(2025, 3, 30, in: calendar)
    let grid = MonthGrid(containing: day, today: day, calendar: calendar)
    #expect(grid.weeks.flatMap { $0 }.filter(\.isInMonth).map(\.number) == Array(1...31))
}

@MainActor @Test func navigation() {
    let calendar = calendar()
    let model = CalendarModel(now: date(2026, 12, 31, in: calendar), calendar: calendar)
    #expect(model.title == "December 2026")
    model.moveMonths(by: 1)
    #expect(model.title == "January 2027")
    #expect(!model.isShowingToday)
    model.moveYears(by: -3)
    #expect(model.title == "January 2024")
    model.showToday()
    #expect(model.title == "December 2026")
}

@MainActor @Test func refreshFollowsTodayOnlyFromCurrentMonth() {
    let calendar = calendar()
    let newYear = date(2027, 1, 1, in: calendar)

    let following = CalendarModel(now: date(2026, 12, 31, in: calendar), calendar: calendar)
    following.refresh(now: newYear, calendar: calendar)
    #expect(following.title == "January 2027")
    #expect(following.todayNumber == 1)

    // Browsing elsewhere stays put, even when the time zone moves west.
    let browsing = CalendarModel(now: date(2026, 12, 31, in: calendar), calendar: calendar)
    browsing.moveMonths(by: 5)
    browsing.refresh(now: newYear, calendar: CalendarCoreTests.calendar("America/Los_Angeles"))
    #expect(browsing.title == "May 2027")
}
