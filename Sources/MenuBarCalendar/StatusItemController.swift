import AppKit
import CalendarCore
import SwiftUI

/// Owns the menu bar icon and the calendar that drops down from it.
@MainActor
final class StatusItemController: NSObject, NSPopoverDelegate {
    private let model: CalendarModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()
    private var keyMonitor: Any?

    init(model: CalendarModel) {
        self.model = model
        super.init()

        let content = NSHostingController(rootView: CalendarView(model: model))
        content.sizingOptions = .preferredContentSize
        popover.contentViewController = content
        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self

        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)
        updateIcon()
    }

    func updateIcon() {
        let day = model.todayNumber
        let image = NSImage(systemSymbolName: "\(day).calendar", accessibilityDescription: nil)
            ?? NSImage(systemSymbolName: "calendar", accessibilityDescription: nil)
        let sized = image?.withSymbolConfiguration(.init(pointSize: 15, weight: .regular))
        sized?.isTemplate = true
        statusItem.button?.image = sized
        statusItem.button?.setAccessibilityLabel("Calendar, \(model.fullDescription(of: model.today))")
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
            return
        }
        model.refresh()
        model.showToday()
        updateIcon()
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    // MARK: Keyboard

    func popoverDidShow(_ notification: Notification) {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let handled = MainActor.assumeIsolated { self?.handleKey(event) ?? false }
            return handled ? nil : event
        }
    }

    func popoverDidClose(_ notification: Notification) {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
    }

    private func handleKey(_ event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .option, .control])
        let characters = event.charactersIgnoringModifiers?.lowercased()
        if modifiers == .command, characters == "q" {
            NSApp.terminate(nil)
            return true
        }
        guard modifiers.isEmpty else { return false }

        switch event.specialKey {
        case .leftArrow: model.moveMonths(by: -1)
        case .rightArrow: model.moveMonths(by: 1)
        case .upArrow: model.moveYears(by: -1)
        case .downArrow: model.moveYears(by: 1)
        default:
            switch characters {
            case "t": model.showToday()
            case "\u{1B}": popover.performClose(nil)
            default: return false
            }
        }
        return true
    }
}
