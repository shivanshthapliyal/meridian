import AppKit
import SwiftUI
import Combine
import MeridianCore
@main
enum MeridianEntry {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var eventMonitor: Any?
    let store = ClockStore()
    var menuBarTimer: Timer?
    var cancellables = Set<AnyCancellable>()
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "globe",
                accessibilityDescription: "Meridian"
            )
            button.imagePosition = .imageLeading
            button.target = self
            button.action = #selector(handleClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        let hostingController = NSHostingController(
            rootView: MeridianView(store: store)
        )
        hostingController.view.layer?.backgroundColor = .clear

        popover = NSPopover()
        popover.contentSize = NSSize(width: 400, height: computePopoverHeight())
        popover.behavior = .transient
        popover.delegate = self
        popover.contentViewController = hostingController

        menuBarTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateMenuBarTitle()
        }
        updateMenuBarTitle()

        store.$menuBarZoneId.sink { [weak self] _ in
            self?.updateMenuBarTitle()
        }.store(in: &cancellables)

        // Resize popover when zones or search bar visibility change
        store.$selectedZoneIds.sink { [weak self] _ in
            DispatchQueue.main.async {
                self?.updatePopoverSize()
            }
        }.store(in: &cancellables)
        store.$showSearchBar.sink { [weak self] _ in
            DispatchQueue.main.async {
                self?.updatePopoverSize()
            }
        }.store(in: &cancellables)

        store.$isPinned.sink { [weak self] pinned in
            self?.popover.behavior = pinned ? .applicationDefined : .transient
            if pinned {
                self?.stopEventMonitor()
            } else if self?.popover.isShown == true {
                self?.startEventMonitor()
            }
        }.store(in: &cancellables)

        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 13 {
                DispatchQueue.main.async { self?.togglePopover() }
            }
        }
    }

    func updateMenuBarTitle() {
        guard let zone = store.menuBarZone else {
            statusItem.button?.title = ""
            return
        }
        let formatter = DateFormatter()
        formatter.dateFormat = store.use24Hour ? "HH:mm" : "h:mm a"
        formatter.timeZone = zone.timeZone
        statusItem.button?.title = " \(formatter.string(from: Date()))"
    }

    func computePopoverHeight() -> CGFloat {
        let headerHeight: CGFloat = 70       // title + date
        let searchBarHeight: CGFloat = store.showSearchBar ? 50 : 0
        let perRow: CGFloat = 64
        let maxRows = 5
        let zoneCount = min(store.selectedZones.count, maxRows)
        let listHeight = CGFloat(zoneCount) * perRow + 12  // +padding
        let sliderHeight: CGFloat = 30
        let footerHeight: CGFloat = 45
        return headerHeight + searchBarHeight + listHeight + sliderHeight + footerHeight
    }

    func updatePopoverSize() {
        let newHeight = computePopoverHeight()
        popover.contentSize = NSSize(width: 400, height: newHeight)
    }

    @objc func handleClick() {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            togglePopover()
        }
    }

    // MARK: - Context Menu (Right-Click)

    func showContextMenu() {
        let menu = NSMenu()

        // Menu bar display
        let displayItem = NSMenuItem(title: "Show in Menu Bar", action: nil, keyEquivalent: "")
        let displayMenu = NSMenu()
        let noneItem = NSMenuItem(
            title: "Globe Only",
            action: #selector(setMenuBarZone(_:)),
            keyEquivalent: ""
        )
        noneItem.target = self
        noneItem.representedObject = nil as String?
        if store.menuBarZoneId == nil { noneItem.state = .on }
        displayMenu.addItem(noneItem)
        displayMenu.addItem(.separator())
        for zone in store.selectedZones {
            let item = NSMenuItem(
                title: "\(zone.flagEmoji) \(zone.label)",
                action: #selector(setMenuBarZone(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = zone.id
            if store.menuBarZoneId == zone.id { item.state = .on }
            displayMenu.addItem(item)
        }
        displayItem.submenu = displayMenu
        menu.addItem(displayItem)

        menu.addItem(.separator())

        // Slider step
        let stepItem = NSMenuItem(title: "Slider Step", action: nil, keyEquivalent: "")
        let stepMenu = NSMenu()
        for option in ClockStore.stepOptions {
            let item = NSMenuItem(
                title: option.label,
                action: #selector(setSliderStep(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = option.value
            if abs(store.sliderStep - option.value) < 0.001 { item.state = .on }
            stepMenu.addItem(item)
        }
        stepItem.submenu = stepMenu
        menu.addItem(stepItem)

        // Time format
        let formatItem = NSMenuItem(
            title: store.use24Hour ? "Switch to 12h" : "Switch to 24h",
            action: #selector(toggleTimeFormat),
            keyEquivalent: ""
        )
        formatItem.target = self
        menu.addItem(formatItem)

        let copyAllItem = NSMenuItem(title: "Copy All Times", action: #selector(copyAllTimes), keyEquivalent: "")
        copyAllItem.target = self
        menu.addItem(copyAllItem)

        let searchBarItem = NSMenuItem(
            title: "Show Search Bar",
            action: #selector(toggleSearchBar),
            keyEquivalent: ""
        )
        searchBarItem.target = self
        searchBarItem.state = store.showSearchBar ? .on : .off
        menu.addItem(searchBarItem)

        menu.addItem(.separator())

        // Launch at login
        let loginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(toggleLaunchAtLogin),
            keyEquivalent: ""
        )
        loginItem.target = self
        loginItem.state = store.isLaunchAtLoginEnabled ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(.separator())

        // Reset
        let resetItem = NSMenuItem(
            title: "Reset to Default Zones",
            action: #selector(resetZones),
            keyEquivalent: ""
        )
        resetItem.target = self
        menu.addItem(resetItem)

        let updateItem = NSMenuItem(title: "Check for Updates...", action: #selector(checkForUpdates), keyEquivalent: "")
        updateItem.target = self
        menu.addItem(updateItem)

        menu.addItem(.separator())

        // Quit
        let quitItem = NSMenuItem(
            title: "Quit Meridian",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    // MARK: - Menu Actions

    @objc func setMenuBarZone(_ sender: NSMenuItem) {
        store.menuBarZoneId = sender.representedObject as? String
    }
    @objc func setSliderStep(_ sender: NSMenuItem) {
        if let v = sender.representedObject as? Double { store.sliderStep = v }
    }
    @objc func toggleTimeFormat() { store.use24Hour.toggle() }
    @objc func toggleSearchBar() { store.showSearchBar.toggle() }
    @objc func toggleLaunchAtLogin() { store.toggleLaunchAtLogin() }
    @objc func resetZones() { store.resetToDefaults() }
    @objc func checkForUpdates() {
        let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
        let url = URL(string: "https://api.github.com/repos/shivanshthapliyal/meridian/releases/latest")!
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tag = json["tag_name"] as? String else {
                DispatchQueue.main.async {
                    NSWorkspace.shared.open(URL(string: "https://github.com/shivanshthapliyal/meridian/releases")!)
                }
                return
            }
            let latest = tag.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
            DispatchQueue.main.async {
                if latest.compare(currentVersion, options: .numeric) == .orderedDescending {
                    let alert = NSAlert()
                    alert.messageText = "Update Available"
                    alert.informativeText = "Meridian v\(latest) is available (you have v\(currentVersion))."
                    alert.addButton(withTitle: "Download")
                    alert.addButton(withTitle: "Later")
                    if alert.runModal() == .alertFirstButtonReturn {
                        NSWorkspace.shared.open(URL(string: "https://github.com/shivanshthapliyal/meridian/releases/latest")!)
                    }
                } else {
                    let alert = NSAlert()
                    alert.messageText = "You're Up to Date"
                    alert.informativeText = "Meridian v\(currentVersion) is the latest version."
                    alert.addButton(withTitle: "OK")
                    alert.runModal()
                }
            }
        }.resume()
    }
    @objc func copyAllTimes() {
        let text = MeridianCore.TimeFormatter.formatAll(
            zones: store.selectedZones,
            date: Date().addingTimeInterval(store.offsetHours * 3600),
            use24Hour: store.use24Hour
        )
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
    @objc func quitApp() { NSApplication.shared.terminate(nil) }

    // MARK: - Popover

    @objc func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            closePopover()
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
            if !store.isPinned { startEventMonitor() }
        }
    }

    func closePopover() {
        popover.performClose(nil)
        stopEventMonitor()
        store.offsetHours = 0
    }

    func popoverDidClose(_ notification: Notification) {
        stopEventMonitor()
        store.offsetHours = 0
    }

    func startEventMonitor() {
        stopEventMonitor()
        eventMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            guard let self = self else { return }
            if self.popover.isShown && !self.store.isPinned {
                self.closePopover()
            }
        }
    }

    func stopEventMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }
}
