//
//  main.swift
//  PopupDismissal tests
//
//  Dismissing a popup must not leave the settings window in front (customWc.swift). The app has no test
//  target, so scripts/test-popup-dismissal.sh compiles this with that one file and runs it.
//

import Cocoa

/// globalFile.swift's global, which customWc.swift reads.
var arrAlertWcObj = [customWc]()

private var failures: [String] = []

private func check(_ condition: Bool, _ name: String) {
    print("\(condition ? "PASS" : "FAIL") \(name)")
    if !condition { failures.append(name) }
}

check(PopupDismissal.settingsAction(settingsVisible: true, settingsWasFrontBeforePopup: false) == .sendBack,
      "settings brought forward by the popup is sent back")
check(PopupDismissal.settingsAction(settingsVisible: true, settingsWasFrontBeforePopup: true) == .leaveAlone,
      "settings the user was already using stays")
check(PopupDismissal.settingsAction(settingsVisible: false, settingsWasFrontBeforePopup: false) == .leaveAlone,
      "no visible settings window means nothing to do")
check(PopupDismissal.settingsAction(settingsVisible: false, settingsWasFrontBeforePopup: true) == .leaveAlone,
      "hidden settings is never shown")

// Wiring: closing the popup window hides a settings window that was not in front before.
private let OFFSCREEN_FRAME = NSRect(x: -20_000, y: -20_000, width: 200, height: 100)
_ = NSApplication.shared

private func offscreenWindow() -> NSWindow {
    let window = NSWindow(contentRect: OFFSCREEN_FRAME, styleMask: [.titled, .closable], backing: .buffered, defer: false)
    window.alphaValue = 0
    window.isReleasedWhenClosed = false
    return window
}

private let settings = offscreenWindow()
private let popup = offscreenWindow()
private let popupController = customWc(window: popup)
popup.delegate = popupController
settings.orderFront(nil)
popupController.recordSettingsWindow(settings, wasFront: false)
popup.orderFront(nil)
popup.close()
check(!settings.isVisible, "closing the popup sends the settings window back")

private let userSettings = offscreenWindow()
private let userPopup = offscreenWindow()
private let userPopupController = customWc(window: userPopup)
userPopup.delegate = userPopupController
userSettings.orderFront(nil)
userPopupController.recordSettingsWindow(userSettings, wasFront: true)
userPopup.orderFront(nil)
userPopup.close()
check(userSettings.isVisible, "settings the user was using stays after the popup closes")

if failures.isEmpty {
    print("All popup dismissal checks passed")
    exit(0)
}
print("\(failures.count) FAILED")
exit(1)
