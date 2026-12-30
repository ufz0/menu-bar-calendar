import CalendarCore
import SwiftUI

struct CalendarView: View {
    let model: CalendarModel

    private static let cellWidth: CGFloat = 36
    private static let cellHeight: CGFloat = 30

    var body: some View {
        VStack(spacing: 8) {
            header
            weekdayRow
            days
            Divider()
            footer
        }
        .padding(12)
        .fixedSize()
    }

    private var header: some View {
        HStack(spacing: 2) {
            navigationButton("chevron.left.2", "Previous year (↑)") { model.moveYears(by: -1) }
            navigationButton("chevron.left", "Previous month (←)") { model.moveMonths(by: -1) }
            Text(model.title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            navigationButton("chevron.right", "Next month (→)") { model.moveMonths(by: 1) }
            navigationButton("chevron.right.2", "Next year (↓)") { model.moveYears(by: 1) }
        }
        .frame(width: Self.cellWidth * 7)
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(model.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: Self.cellWidth)
            }
        }
        .accessibilityHidden(true)
    }

    private var days: some View {
        VStack(spacing: 0) {
            ForEach(Array(model.grid.weeks.enumerated()), id: \.offset) { _, week in
                HStack(spacing: 0) {
                    ForEach(week) { day in
                        dayCell(day)
                    }
                }
            }
        }
    }

    private func dayCell(_ day: MonthGrid.Day) -> some View {
        Text(verbatim: "\(day.number)")
            .font(.body.monospacedDigit().weight(day.isToday ? .semibold : .regular))
            .foregroundStyle(foreground(for: day))
            .frame(width: Self.cellWidth, height: Self.cellHeight)
            .background {
                if day.isToday {
                    Circle().fill(Color.accentColor).frame(width: 27, height: 27)
                }
            }
            .accessibilityLabel(model.fullDescription(of: day.date))
    }

    private func foreground(for day: MonthGrid.Day) -> AnyShapeStyle {
        if day.isToday { return AnyShapeStyle(.white) }
        if !day.isInMonth { return AnyShapeStyle(.tertiary) }
        return day.isWeekend ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary)
    }

    private var footer: some View {
        HStack {
            Button("Today") { model.showToday() }
                .disabled(model.isShowingToday)
                .help("Go to today (T)")
            Spacer()
            Menu {
                Toggle("Launch at Login", isOn: Binding(
                    get: { LoginItem.isEnabled },
                    set: { LoginItem.setEnabled($0) }
                ))
                Divider()
                Button("Quit Menu Bar Calendar") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "gearshape")
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .fixedSize()
            .accessibilityLabel("Settings")
        }
        .buttonStyle(.borderless)
        .focusable(false)
    }

    private func navigationButton(
        _ symbol: String, _ label: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .buttonRepeatBehavior(.enabled)
        .focusable(false)
        .help(label)
        .accessibilityLabel(label)
    }
}
