//
//  customWc.swift
//  Late No More
//
//  Created by Manish Jain on 18/06/25.
//

import Cocoa

/// What to do with the settings window when a popup closes.
enum SettingsAfterDismissal {
    case leaveAlone
    case sendBack
}

enum PopupDismissal {
    /// The settings window is opened at launch and then sits behind other apps. Clicking a popup activates
    /// the app, which brings that window forward, so it is what the user sees once the popup is gone.
    /// Dismissing is not a request for Settings: unless the user was already working in it, put it back.
    static func settingsAction(settingsVisible: Bool, settingsWasFrontBeforePopup: Bool) -> SettingsAfterDismissal {
        if settingsVisible && !settingsWasFrontBeforePopup {
            return .sendBack
        }
        return .leaveAlone
    }
}

class customWc: NSWindowController, NSWindowDelegate {

    private weak var settingsWindow: NSWindow?
    private var settingsWasFrontBeforePopup = false

    func recordSettingsWindow(_ window: NSWindow?, wasFront: Bool) {
        settingsWindow = window
        settingsWasFrontBeforePopup = wasFront
    }

    func recordSettingsWindowBeforeShowing(_ window: NSWindow?) {
        recordSettingsWindow(window, wasFront: NSApp.isActive && (window?.isKeyWindow ?? false))
    }

    func windowWillClose(_ notification: Notification) {
        let action = PopupDismissal.settingsAction(
            settingsVisible: settingsWindow?.isVisible ?? false,
            settingsWasFrontBeforePopup: settingsWasFrontBeforePopup
        )
        if action == .sendBack {
            settingsWindow?.orderOut(nil)
        }
        settingsWindow = nil
    }

    override func windowDidLoad() {
        super.windowDidLoad()
    
        // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        for i in 0..<arrAlertWcObj.count{
            let wc = arrAlertWcObj[i]
            if wc.window == self.window{
                arrAlertWcObj.remove(at: i)
                break;
            }
        }
        return true
    }
}

