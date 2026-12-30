// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MenuBarCalendar",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "CalendarCore"),
        .executableTarget(name: "MenuBarCalendar", dependencies: ["CalendarCore"]),
        .testTarget(name: "CalendarCoreTests", dependencies: ["CalendarCore"]),
    ]
)
