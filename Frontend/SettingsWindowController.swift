import AppKit
import SwiftUI

final class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?
    private weak var currentController: DockController?
    private var rustProcess: Process?

    private override init() {
        super.init()
    }

    func show(dockController: DockController) {
        self.currentController = dockController

        if focusExistingRustSettings() {
            return
        }

        if launchRustSettings() {
            return
        }

        // Fallback to legacy SwiftUI settings window only if the Rust binary is unavailable
        showLegacySwiftUISettings(dockController: dockController)
    }

    private func focusExistingRustSettings() -> Bool {
        if let running = rustProcess, running.isRunning {
            if let app = NSRunningApplication(processIdentifier: running.processIdentifier) {
                app.unhide()
                app.activate(options: [.activateAllWindows])
                return true
            }
        }

        if let existing = NSWorkspace.shared.runningApplications.first(where: {
            $0.executableURL?.lastPathComponent == "scindo-settings"
        }) {
            existing.unhide()
            existing.activate(options: [.activateAllWindows])
            return true
        }

        return false
    }

    private func launchRustSettings() -> Bool {
        guard let binaryURL = resolveRustBinaryURL() else {
            return false
        }

        let process = Process()
        process.executableURL = binaryURL
        process.currentDirectoryURL = binaryURL.deletingLastPathComponent()

        do {
            try process.run()
            self.rustProcess = process

            // Activate once the winit window finishes initializing
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                NSRunningApplication(processIdentifier: process.processIdentifier)?
                    .activate(options: [.activateAllWindows])
            }
            return true
        } catch {
            NSLog("[SettingsWindowController] Failed to launch scindo-settings: \(error)")
            return false
        }
    }

    private func resolveRustBinaryURL() -> URL? {
        let fm = FileManager.default

        if let aux = Bundle.main.url(forAuxiliaryExecutable: "scindo-settings"),
           fm.isExecutableFile(atPath: aux.path) {
            return aux
        }

        if let res = Bundle.main.url(forResource: "scindo-settings", withExtension: nil),
           fm.isExecutableFile(atPath: res.path) {
            return res
        }

        let devFallback = URL(fileURLWithPath: "/Users/myth/Desktop/Code/MacVolumeDialSwift/scindo-settings-rs/target/release/scindo-settings")
        if fm.isExecutableFile(atPath: devFallback.path) {
            return devFallback
        }

        return nil
    }

    private func showLegacySwiftUISettings(dockController: DockController) {
        if let existing = window {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let newWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 600),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        newWindow.title = "VolumeDial Preferences"
        newWindow.titleVisibility = .hidden
        newWindow.titlebarAppearsTransparent = true
        newWindow.isMovableByWindowBackground = true
        newWindow.isReleasedWhenClosed = false
        newWindow.backgroundColor = .clear
        newWindow.isOpaque = false
        newWindow.hasShadow = true
        newWindow.center()

        let hosting = NSHostingView(rootView: SettingsView(controller: dockController))
        hosting.autoresizingMask = [.width, .height]
        newWindow.contentView = hosting
        newWindow.delegate = self

        self.window = newWindow

        newWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    public func windowWillClose(_ notification: Notification) {
        window?.contentView = nil
        window = nil
    }
}
