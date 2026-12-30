# Menu Bar Calendar

A small macOS menu bar app for checking which weekday a date falls on. The icon shows today's
date; click it to drop down a month calendar. Weeks always start on Monday.

Native Swift (AppKit status item, SwiftUI view), no dependencies. Needs macOS 14 or later, and
Xcode to build.

## Install

```sh
make install   # builds, copies to /Applications and opens it
```

To start it automatically, turn on **Launch at Login** in the gear menu.

## Use

| Action              | Mouse   | Key     |
| ------------------- | ------- | ------- |
| Previous/next month | `‹` `›` | `←` `→` |
| Previous/next year  | `«` `»` | `↑` `↓` |
| Back to today       | Today   | `T`     |
| Close               | Click elsewhere | `Esc` |
| Quit                | Gear menu | `⌘Q`  |

The calendar opens on the current month every time.

## Develop

```sh
make run    # build and open build/Menu Bar Calendar.app
make test   # run the tests
make icon   # redraw Resources/AppIcon.icns
```

`Sources/CalendarCore` holds the date logic, `Sources/MenuBarCalendar` the app itself.

## License

[MIT](LICENSE)
