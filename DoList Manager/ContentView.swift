//
//  ContentView.swift
//  todo-llist-manager
//

import SwiftUI
import SwiftData
import ServiceManagement

// MARK: - Theme

enum AppTheme: String, CaseIterable {
    case system = "system"
    case light  = "light"
    case dark   = "dark"

    var label: String {
        switch self {
        case .system: return "System"
        case .light:  return "Light"
        case .dark:   return "Dark"
        }
    }
    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light:  return "sun.max"
        case .dark:   return "moon"
        }
    }
    var colorScheme: ColorScheme? {
        switch self { case .system: return nil; case .light: return .light; case .dark: return .dark }
    }
}

// MARK: - ContentView

struct ContentView: View {
    @State private var selectedID: UUID?   = nil
    @State private var showSettings: Bool  = false
    @AppStorage("appTheme") private var themeRaw: String = AppTheme.system.rawValue

    @Query(sort: \TodoList.createdAt) private var lists: [TodoList]

    private var selectedList: TodoList? { lists.first { $0.id == selectedID } }
    private var theme: AppTheme { AppTheme(rawValue: themeRaw) ?? .system }

    var body: some View {
        HStack(spacing: 0) {

            // ── Sidebar ─────────────────────────────────────────
            TodoListSidebar(
                selectedID: $selectedID,
                showSettings: $showSettings
            )
            .frame(width: 150)
            .background(Color.primary.opacity(0.02))

            // ── Detail / Settings pane ───────────────────────────
            Group {
                if showSettings {
                    SettingsPane(themeRaw: $themeRaw)
                        .transition(.opacity)
                } else if let list = selectedList {
                    if list.listType == .notebook {
                        NotebookDetailView(list: list).id(list.id)
                    } else {
                        TodoDetailView(list: list).id(list.id)
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "tray")
                            .font(.system(size: 32, weight: .thin))
                            .foregroundStyle(.tertiary)
                        Text("Select a list")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .animation(.easeInOut(duration: 0.18), value: showSettings)
        }
        .frame(width: 400, height: 380)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear { applyAppearance() }
        .onChange(of: themeRaw) { applyAppearance() }
        .onChange(of: lists.count) {
            if selectedID != nil, selectedList == nil { selectedID = nil }
        }
        .onChange(of: selectedID) {
            if selectedID != nil {
                showSettings = false
            }
        }
    }

    private func applyAppearance() {
        switch theme {
        case .dark:   NSApp.appearance = NSAppearance(named: .darkAqua)
        case .light:  NSApp.appearance = NSAppearance(named: .aqua)
        case .system: NSApp.appearance = nil
        }
    }
}

// MARK: - Settings Pane

struct SettingsPane: View {
    @Binding var themeRaw: String
    private var theme: AppTheme { AppTheme(rawValue: themeRaw) ?? .system }
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    private var appVersion: String {
        return "1.0"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            // ── Theme ────────────────────────────────────
            VStack(alignment: .leading, spacing: 8) {
                Text("Appearance")
                    .font(.system(size: 12, weight: .medium))
                
                Picker("", selection: $themeRaw) {
                    Text("System").tag(AppTheme.system.rawValue)
                    Text("Light").tag(AppTheme.light.rawValue)
                    Text("Dark").tag(AppTheme.dark.rawValue)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            
            // ── Startup ────────────────────────────────────
            VStack(alignment: .leading, spacing: 8) {
                Text("Startup")
                    .font(.system(size: 12, weight: .medium))
                
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 12))
                    .onChange(of: launchAtLogin) { _, newValue in
                        do {
                            if newValue {
                                if SMAppService.mainApp.status == .enabled { return }
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            print("Failed to update login item: \(error)")
                            launchAtLogin = SMAppService.mainApp.status == .enabled
                        }
                    }
            }
            
            // ── About ────────────────────────────────────
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "checklist")
                        .font(.system(size: 24))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("DoList manager")
                            .font(.system(size: 13, weight: .bold))
                        Text("Version \(appVersion)")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                
                VStack(spacing: 6) {
                    InfoRow(label: "Developer", value: "Naveen Renati")
                    InfoRow(label: "Platform", value: "macOS 14+")
                }
                .padding(.top, 4)
            }
            
            Spacer()

            // ── Footer ────────────────────────────────────
            HStack {
                Link(destination: URL(string: "https://github.com/naveenrenati/DoList-Manager")!) {
                    Text("GitHub")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.primary.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .help("View Source Code on GitHub")

                Spacer()
                
                Button(role: .destructive, action: {
                    NSApplication.shared.terminate(nil)
                }) {
                    Text("Quit")
                        .font(.system(size: 12, weight: .medium))
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red.opacity(0.8))
                .controlSize(.small)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 11))
                .foregroundStyle(.primary)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [TodoList.self, TodoItem.self], inMemory: true)
}
