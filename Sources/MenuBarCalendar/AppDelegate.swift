import AppKit
import CalendarCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = CalendarModel()
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItemController = StatusItemController(model: model)

        let center = NotificationCenter.default
        for name in [Notification.Name.NSCalendarDayChanged, .NSSystemTimeZoneDidChange,
                     .NSSystemClockDidChange, NSLocale.currentLocaleDidChangeNotification] {
            center.addObserver(self, selector: #selector(dateContextChanged), name: name, object: nil)
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(dateContextChanged), name: NSWorkspace.didWakeNotification, object: nil)
    }

    // These notifications can arrive on any thread.
    @objc nonisolated private func dateContextChanged() {
        Task { @MainActor in
            model.refresh()
            statusItemController?.updateIcon()
        }
    }
}
