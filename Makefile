APP := build/Menu Bar Calendar.app
INSTALLED := /Applications/Menu Bar Calendar.app

.PHONY: app run install test icon clean

app:
	swift build -c release
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp "$$(swift build -c release --show-bin-path)/MenuBarCalendar" "$(APP)/Contents/MacOS/"
	cp Resources/Info.plist "$(APP)/Contents/"
	cp Resources/AppIcon.icns "$(APP)/Contents/Resources/"
	codesign --force --sign - "$(APP)"

run: app
	-pkill -x MenuBarCalendar
	open "$(APP)"

install: app
	-pkill -x MenuBarCalendar
	rm -rf "$(INSTALLED)"
	cp -R "$(APP)" "$(INSTALLED)"
	open "$(INSTALLED)"

test:
	swift test

icon:
	swift scripts/make-icon.swift

clean:
	rm -rf .build build
