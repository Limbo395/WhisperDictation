//
//  MenuBarView.swift
//  WhisperDictation
//
//  SwiftUI view for the menu bar contents.
//

import SwiftUI

struct MenuBarView: View {
    @StateObject private var viewModel: MenuBarViewModel
    private let menuWidth: CGFloat = 300

    init(viewModel: MenuBarViewModel = MenuBarViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            statusSection

            Divider()
                .padding(.bottom, 6)
                .padding(.top, 8)

            historySection
                .padding(.bottom, 4)

            Divider()
                .padding(.vertical, 6)

            microphoneSection

            Divider()
                .padding(.vertical, 6)

            if viewModel.shouldShowTranslationHint {
                TranslationHintBanner {
                    viewModel.dismissTranslationHint()
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
            }
            
            SettingsLink {
                menuActionRow(
                    title: "Settings",
                    subtitle: "API key, translation, launch at login",
                    icon: "gearshape"
                )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)

            Divider()
                .padding(.vertical, 6)

            Button {
                viewModel.quitApp()
            } label: {
                menuActionRow(
                    title: "Quit Speakly",
                    subtitle: "Close the app completely",
                    icon: "power",
                    showsDisclosureIndicator: false
                )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
        }
        .frame(width: menuWidth)
        .padding(.vertical, 8)
        .background(MenuBarWindowAccessor())
    }

    // MARK: - Status Section

    @ViewBuilder
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                ZStack {
                    Circle()
                        .fill(viewModel.hasValidKey ? Color.green.opacity(0.18) : Color.orange.opacity(0.2))
                        .frame(width: 34, height: 34)

                    Image(systemName: viewModel.hasValidKey ? "waveform.badge.mic" : "key.slash")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(viewModel.hasValidKey ? .green : .orange)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.hasValidKey ? "Ready to Dictate" : "Finish Setup")
                        .font(.headline)

                    Text(viewModel.hasValidKey ? "Hold Option to start speaking anywhere." : "Add your OpenAI API key in Settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)
            }

            HStack(spacing: 8) {
                Label(viewModel.hasValidKey ? "Configured" : "API key missing", systemImage: "circle.fill")
                    .font(.caption)
                    .foregroundStyle(viewModel.hasValidKey ? .green : .orange)
                    .labelStyle(.titleAndIcon)

                Spacer(minLength: 8)

                shortcutBadge
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
    }

    // MARK: - History Section

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Recent Dictation")
                        .font(.headline)
                    Text(viewModel.historyItems.isEmpty ? "Your latest transcriptions will appear here." : "Click copy to reuse a recent transcription.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                if !viewModel.historyItems.isEmpty {
                    Text("\(viewModel.historyItems.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.secondary.opacity(0.12), in: Capsule())
                }
            }
            .padding(.horizontal, 12)

            if viewModel.historyItems.isEmpty {
                ContentUnavailableView {
                    Label("No transcriptions yet", systemImage: "text.badge.plus")
                } description: {
                    Text("Hold Option, speak, and your recent results will show up here.")
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            } else {
                ForEach(viewModel.historyItems) { item in
                    HistoryRowView(
                        item: item,
                        isCopied: viewModel.copiedHistoryItemID == item.id
                    ) {
                        viewModel.copyHistoryItem(item)
                    }
                    .padding(.horizontal, 12)
                }
            }
        }
    }

    // MARK: - Microphone Section

    private var microphoneSection: some View {
        Menu {
            ForEach(viewModel.availableDevices) { device in
                Button {
                    viewModel.selectDevice(device)
                } label: {
                    HStack {
                        if device.uid == viewModel.selectedDeviceUID {
                            Image(systemName: "checkmark")
                        }
                        Text(device.name)
                    }
                }
            }

            if viewModel.availableDevices.isEmpty {
                Text("No microphones found")
                    .foregroundColor(.secondary)
            }

            Divider()

            Button("Refresh Devices") {
                viewModel.refreshDevices()
            }
        } label: {
            menuActionRow(
                title: "Microphone",
                subtitle: viewModel.selectedMicrophoneName,
                icon: "mic.fill"
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }

    private var shortcutBadge: some View {
        HStack(spacing: 6) {
            Text("Hold")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("⌥")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 5))
        }
    }

    private func menuActionRow(
        title: String,
        subtitle: String,
        icon: String,
        showsDisclosureIndicator: Bool = true
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            Spacer(minLength: 8)

            if showsDisclosureIndicator {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .contentShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct HistoryRowView: View {
    let item: TranscriptionHistoryStore.Item
    let isCopied: Bool
    let copyAction: () -> Void
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.text)
                    .font(.caption)
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(item.timestamp.formatted(.relative(presentation: .named)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Button(action: copyAction) {
                ZStack {
                    Image(systemName: "doc.on.doc")
                        .opacity(isCopied ? 0 : 1)
                        .scaleEffect(isCopied ? 0.7 : 1)

                    Image(systemName: "checkmark")
                        .opacity(isCopied ? 1 : 0)
                        .scaleEffect(isCopied ? 1 : 0.7)
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(isCopied ? .green : .primary)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(backgroundColor)
                )
            }
            .buttonStyle(.plain)
            .help(isCopied ? "Copied" : "Copy transcription")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(backgroundColor)
        )
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.16)) {
                isHovered = hovering
            }
        }
        .animation(.spring(response: 0.22, dampingFraction: 0.78), value: isCopied)
    }

    private var backgroundColor: Color {
        if isCopied {
            return .green.opacity(0.14)
        }

        if isHovered {
            return Color.secondary.opacity(0.10)
        }

        return Color.secondary.opacity(0.05)
    }
}

// MARK: - Translation Hint Banner

private struct TranslationHintBanner: View {
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.caption)
                    .foregroundColor(.blue)
                Text("Auto Translation Available")
                    .font(.caption)
                    .fontWeight(.medium)
                Spacer()
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            
            Text("Enable in Settings to translate speech to your keyboard language.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(8)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(6)
    }
}

// MARK: - Menu Bar Window Accessor

private struct MenuBarWindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            context.coordinator.setupMonitors(for: view)
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        private var clickMonitor: Any?
        private var appDeactivationObserver: NSObjectProtocol?
        private weak var window: NSWindow?
        
        func setupMonitors(for view: NSView) {
            guard let window = view.window else { return }
            self.window = window
            
            // Monitor for clicks outside the window
            clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
                self?.closeWindow()
            }
            
            // Monitor for app deactivation (switching to another app)
            appDeactivationObserver = NotificationCenter.default.addObserver(
                forName: NSApplication.didResignActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.closeWindow()
            }
        }
        
        private func closeWindow() {
            window?.close()
        }
        
        deinit {
            if let monitor = clickMonitor {
                NSEvent.removeMonitor(monitor)
            }
            if let observer = appDeactivationObserver {
                NotificationCenter.default.removeObserver(observer)
            }
        }
    }
}
