import SwiftUI
import AppKit

enum SettingsKey {
    static let largeFileMB = "largeFileMB"
    static let oldFileDays = "oldFileDays"
    static let downloadDays = "downloadDays"
    static let sounds = "playSounds"
    static let animatedFussel = "animatedFussel"
    static let appearance = "appearance"
    static let showSidebar = "showSidebar"
    static let showInDock = "showInDock"
    static let excludedFolders = "excludedFolders"
}

/// What Fussel calls you. Suggested from the Mac account's first name; changed in the tour or in Settings,
/// and an empty name means none. Only ever kept on this Mac.
enum UserName {
    static let key = "userName"
    static let limit = 20
    private static let rendering = CommandLine.arguments.contains { $0.hasPrefix("--render-") }

    static var suggested: String {
        if rendering { return "Alex" }
        return String(NSFullUserName().split(separator: " ").first ?? "").prefix(limit).description
    }

    static var current: String {
        // Screenshots and website videos are public: they show a sample name, never the real one.
        if rendering { return "Alex" }
        let stored = UserDefaults.standard.string(forKey: key) ?? suggested
        return String(stored.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    /// "Hi Dshamil, it's…" with a name, "It's…" without: the sentence still reads well either way.
    static func greet(_ greeting: String, then rest: String) -> String {
        current.isEmpty ? rest.prefix(1).uppercased() + rest.dropFirst() : "\(greeting) \(current), \(rest)"
    }

    /// "All tidy, Dshamil. 433 MB freed." after cleaning.
    static func allTidy(_ freed: Int64) -> String {
        current.isEmpty ? "All tidy. \(freed.byteString) freed." : "All tidy, \(current). \(freed.byteString) freed."
    }

    /// Good morning / afternoon / evening, by the clock.
    static var timeOfDay: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "Good morning"
        case 12..<18: return "Good afternoon"
        default: return "Good evening"
        }
    }
}

extension ScanOptions {
    static var current: ScanOptions {
        let d = UserDefaults.standard
        return ScanOptions(
            largeFileMB: d.object(forKey: SettingsKey.largeFileMB) as? Int ?? 500,
            oldFileDays: d.object(forKey: SettingsKey.oldFileDays) as? Int ?? 365,
            downloadDays: d.object(forKey: SettingsKey.downloadDays) as? Int ?? 30
        )
    }
}

struct SettingsView: View {
    @AppStorage(SettingsKey.largeFileMB) private var largeFileMB = 500
    @AppStorage(SettingsKey.oldFileDays) private var oldFileDays = 365
    @AppStorage(SettingsKey.downloadDays) private var downloadDays = 30
    @State private var openAtLogin = LoginItem.isEnabled
    @AppStorage(FluffWatcher.enabledKey) private var weeklyCheck = true
    @AppStorage(FusselUpdater.autoKey) private var autoUpdate = true
    @AppStorage(SettingsKey.sounds) private var playSounds = false
    @AppStorage(SettingsKey.animatedFussel) private var animatedFussel = false
    @AppStorage(SettingsKey.showInDock) private var showInDock = false
    @AppStorage(SettingsKey.appearance) private var appearance = AppearanceChoice.system.rawValue
    @State private var excluded = Exclusions.folders
    @AppStorage(UserName.key) private var name = UserName.suggested

    private func addExcludedFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = true
        panel.prompt = "Leave Alone"
        guard panel.runModal() == .OK else { return }
        panel.urls.forEach(Exclusions.add)
        excluded = Exclusions.folders
    }

    var body: some View {
        Form {
            Section("You") {
                TextField("Your name", text: $name, prompt: Text("What should I call you?"))
                    .onChange(of: name) { _, new in if new.count > UserName.limit { name = String(new.prefix(UserName.limit)) } }
                Text("Fussel greets you with it now and then. It stays on this Mac.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Section("Appearance") {
                Picker("Style", selection: $appearance) {
                    Text("Match Mac").tag(AppearanceChoice.system.rawValue)
                    Text("Light").tag(AppearanceChoice.light.rawValue)
                    Text("Dark").tag(AppearanceChoice.dark.rawValue)
                    Text("Glass").tag(AppearanceChoice.glass.rawValue)
                    Text("Pure").tag(AppearanceChoice.pure.rawValue)
                }
                // A pop-up menu fits any window width; five segments ran off the left edge.
                .pickerStyle(.menu)
            }
            Section("Leave Alone") {
                ForEach(excluded, id: \.self) { path in
                    HStack {
                        Image(systemName: "folder")
                            .foregroundStyle(.secondary)
                        Text(path.replacingOccurrences(of: FileManager.default.homeDirectoryForCurrentUser.path, with: "~"))
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        Button("Remove") {
                            Exclusions.remove(path)
                            excluded = Exclusions.folders
                        }
                        .controlSize(.small)
                    }
                }
                HStack {
                    Text("Fussel skips these folders in every scan and never cleans anything in them.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Add Folder…") { addExcludedFolder() }
                }
            }
            Section("Permissions") {
                HStack {
                    Text("Full Disk Access, notifications and starting with your Mac.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Check Permissions") {
                        guard let delegate = AppDelegate.shared else { return }
                        delegate.model.showPermissions = true
                        delegate.showMainWindow()
                    }
                }
            }
            Section("Feedback") {
                HStack {
                    Text("Found a problem or have an idea? It opens a short form on GitHub.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Send Feedback") { Feedback.open() }
                }
            }
            Section("Welcome Tour") {
                HStack {
                    Text("A short look at how Fussel works.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Show Tour") {
                        guard let delegate = AppDelegate.shared else { return }
                        delegate.model.showTutorial = true
                        delegate.showMainWindow()
                    }
                }
            }
            Section("Sounds and Motion") {
                Toggle("Play little sounds", isOn: $playSounds)
                Toggle("Animated Fussel at the top", isOn: $animatedFussel)
                Text("Off shows the app icon, as in your Dock. On, Fussel watches your pointer, rocks while he scans and hops after a clean-up.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section("Updates") {
                Toggle("Check for Fussel updates automatically", isOn: $autoUpdate)
                HStack {
                    Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")")
                        .foregroundStyle(.secondary)
                    Spacer()
                    if let updater = AppDelegate.shared?.model.updater {
                        UpdateControls(updater: updater)
                    }
                }
                if let note = AppDelegate.shared?.model.updater.note {
                    Text(note)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }
            Section("Large & Old Files") {
                Picker("Count a file as large from", selection: $largeFileMB) {
                    Text("100 MB").tag(100)
                    Text("250 MB").tag(250)
                    Text("500 MB").tag(500)
                    Text("1 GB").tag(1000)
                    Text("5 GB").tag(5000)
                }
                Picker("Count a file as old after", selection: $oldFileDays) {
                    Text("3 months").tag(90)
                    Text("6 months").tag(180)
                    Text("1 year").tag(365)
                    Text("2 years").tag(730)
                }
            }
            Section("Downloads") {
                Picker("Suggest downloads older than", selection: $downloadDays) {
                    Text("1 week").tag(7)
                    Text("1 month").tag(30)
                    Text("3 months").tag(90)
                    Text("6 months").tag(180)
                }
            }
            Section("General") {
                Toggle("Open Fussel at login", isOn: $openAtLogin)
                    .onChange(of: openAtLogin) { _, enabled in
                        LoginItem.setEnabled(enabled)
                    }
                Toggle("Show Fussel in the Dock", isOn: $showInDock)
                    .onChange(of: showInDock) { _, _ in DockIcon.apply(switched: true) }
                Toggle("Weekly reminder", isOn: $weeklyCheck)
                    .onChange(of: weeklyCheck) { _, enabled in
                        if enabled { Task { _ = await Notifier.requestPermission() } }
                    }
                HStack(alignment: .firstTextBaseline) {
                    Text("If you haven't scanned for a week, Fussel peeks at caches and logs and sends a friendly reminder.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button("Show Example") {
                        Task { await Notifier.showExample() }
                    }
                        .controlSize(.small)
                }
                Text("Fussel lives in the menu bar. Click the little fluff to open it, right-click for more.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// What Settings shows next to the version: a status, and Update Now as soon as there is something new.
private struct UpdateControls: View {
    let updater: FusselUpdater

    var body: some View {
        switch updater.state {
        case .checking:
            ProgressView().controlSize(.small)
            Text("Checking…").font(.system(size: 11)).foregroundStyle(.secondary)
        case .available(let release):
            Text("Fussel \(release.version) is available")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Button("Update Now") { Task { await updater.install() } }
                .keyboardShortcut(.defaultAction)
        case .downloading:
            ProgressView().controlSize(.small)
            Text("Downloading…").font(.system(size: 11)).foregroundStyle(.secondary)
        case .installing:
            ProgressView().controlSize(.small)
            Text("Installing…").font(.system(size: 11)).foregroundStyle(.secondary)
        case .upToDate:
            Text("You're up to date").font(.system(size: 11)).foregroundStyle(.secondary)
            checkButton
        case .failed(let message):
            Text(message).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(2)
            checkButton
        case .idle:
            checkButton
        }
    }

    private var checkButton: some View {
        Button("Check Now") { Task { await updater.check() } }
    }
}

/// Opens a new GitHub issue in the browser, already filled in with what helps to look into it:
/// Fussel's version, the macOS version and the kind of chip. Nothing personal is included.
enum Feedback {
    static func open() {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let os = ProcessInfo.processInfo.operatingSystemVersion
        #if arch(arm64)
        let chip = "Apple silicon"
        #else
        let chip = "Intel"
        #endif
        let body = """
        **What happened, or what would you like?**


        **Steps to see it (if it's a problem)**
        1.

        ---
        Fussel \(version) · macOS \(os.majorVersion).\(os.minorVersion).\(os.patchVersion) · \(chip)
        """
        var components = URLComponents(string: "https://github.com/\(FusselUpdater.owner)/\(FusselUpdater.repo)/issues/new")
        components?.queryItems = [URLQueryItem(name: "body", value: body)]
        if let url = components?.url { NSWorkspace.shared.open(url) }
    }
}
