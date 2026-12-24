import SwiftUI
import AppKit

enum Brand {
    static let accent = Color(red: 0.36, green: 0.30, blue: 0.86)
    static let warm = Color(red: 0.97, green: 0.55, blue: 0.22)
}

extension BundleApp {
    var icon: NSImage {
        NSImage(named: iconName) ?? NSImage()
    }
}

enum TermsText {
    static let body: String = {
        if let url = Bundle.main.url(forResource: "Terms", withExtension: "txt"),
           let text = try? String(contentsOf: url, encoding: .utf8),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return text
        }
        return "The license agreement text could not be loaded."
    }()
}

// MARK: - Selectable terms
// SwiftUI's .textSelection needs macOS 12; this works on macOS 11.

struct SelectableTermsView: NSViewRepresentable {
    let text: String

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        scroll.hasVerticalScroller = true
        scroll.borderType = .noBorder
        scroll.drawsBackground = true
        scroll.backgroundColor = NSColor.textBackgroundColor
        guard let textView = scroll.documentView as? NSTextView else { return scroll }

        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = true
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false

        let para = NSMutableParagraphStyle()
        para.lineSpacing = 3
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11.5),
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: para
        ]
        textView.textStorage?.setAttributedString(NSAttributedString(string: text, attributes: attributes))
        return scroll
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {}
}

// MARK: - Root

struct RootView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        HStack(spacing: 0) {
            SidebarView()
                .frame(width: 212)
            ZStack {
                Color(NSColor.windowBackgroundColor)
                switch model.step {
                case .welcome: WelcomeView()
                case .license: TermsView()
                case .key: KeyView()
                case .install: InstallView()
                case .finish: FinishView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 760, height: 520)
    }
}

// MARK: - Sidebar

struct SidebarView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(nsImage: NSImage(named: "AppIcon") ?? NSImage())
                    .resizable()
                    .frame(width: 36, height: 36)
                VStack(alignment: .leading, spacing: 1) {
                    Text("PhotoForge").font(.system(size: 13, weight: .bold))
                    Text("Setup").font(.system(size: 13, weight: .bold))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 18)

            Divider().opacity(0.6)

            VStack(alignment: .leading, spacing: 15) {
                ForEach(SetupStep.allCases, id: \.self) { step in
                    StepRow(step: step, current: model.step)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)

            Spacer()

            Text("Version \(InstallerInfo.version)")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(NSColor.underPageBackgroundColor))
    }
}

struct StepRow: View {
    let step: SetupStep
    let current: SetupStep

    private var isPast: Bool { step.rawValue < current.rawValue }
    private var isCurrent: Bool { step == current }

    private var labelColor: Color {
        if isCurrent { return .primary }
        if isPast { return Color.primary.opacity(0.7) }
        return .secondary
    }

    var body: some View {
        HStack(spacing: 9) {
            icon
            Text(step.title)
                .font(.system(size: 13, weight: isCurrent ? .semibold : .regular))
                .foregroundColor(labelColor)
        }
    }

    @ViewBuilder private var icon: some View {
        if isPast {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 13))
                .foregroundColor(Brand.accent)
        } else if isCurrent {
            Image(systemName: "circle.inset.filled")
                .font(.system(size: 13))
                .foregroundColor(Brand.accent)
        } else {
            Image(systemName: "circle")
                .font(.system(size: 13))
                .foregroundColor(Color.gray.opacity(0.5))
        }
    }
}

// MARK: - Shared pieces

struct BottomButtons<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 12) {
                content
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
        }
    }
}

struct NoticeBox: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(color)
            Text(text)
                .font(.system(size: 12))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 8).fill(color.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(color.opacity(0.35), lineWidth: 1))
    }
}

struct AppCard: View {
    let app: BundleApp

    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: app.icon)
                .resizable()
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.system(size: 14, weight: .semibold))
                Text("Version \(app.version)")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(app.sizeText)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(NSColor.controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Welcome

struct WelcomeView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Welcome to PhotoForge Setup")
                    .font(.system(size: 24, weight: .bold))
                Text("This setup installs LightCraft, PhotoCraft, or both on your Mac. Paste your license code and setup installs what it unlocks. Click Continue to begin.")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 10) {
                    ForEach(bundleApps) { app in
                        AppCard(app: app)
                    }
                }
                HStack(spacing: 8) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Brand.accent)
                    Text("Have your license code ready. You will enter it after the license agreement.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            BottomButtons {
                Spacer()
                Button("Continue") { model.step = .license }
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
            }
        }
    }
}

// MARK: - License agreement

struct TermsView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text("License Agreement")
                    .font(.system(size: 24, weight: .bold))
                Text("Please read the terms below before you install LightCraft or PhotoCraft.")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                SelectableTermsView(text: TermsText.body)
                .background(Color(NSColor.textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.3), lineWidth: 1))
                .frame(maxHeight: .infinity)
                Toggle("I have read and agree to the License Agreement", isOn: $model.agreed)
                    .font(.system(size: 13))
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            BottomButtons {
                Button("Decline") { model.declineLicense() }
                    .controlSize(.large)
                Spacer()
                Button("Continue") { model.step = .key }
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!model.agreed)
            }
        }
    }
}

// MARK: - License key

struct ProductChoiceCard: View {
    let product: ProductID
    let selected: Bool
    let action: () -> Void

    private var icons: [NSImage] {
        bundleApps.filter { product.appIDs.contains($0.id) }.map { $0.icon }
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 5) {
                    ForEach(Array(icons.enumerated()), id: \.offset) { _, image in
                        Image(nsImage: image)
                            .resizable()
                            .frame(width: 28, height: 28)
                    }
                    Spacer(minLength: 0)
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Brand.accent)
                    }
                }
                Text(product.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text(product.detail)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(selected ? Brand.accent.opacity(0.12) : Color(NSColor.controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(selected ? Brand.accent : Color.gray.opacity(0.25), lineWidth: selected ? 2 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

struct KeyView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                Text("License Key")
                    .font(.system(size: 24, weight: .bold))
                switch model.licenseState {
                case .previouslyActivated(let record):
                    ActivatedCard(
                        record: record,
                        title: "This Mac is already activated",
                        note: "Continue to install \(model.appNamesText)."
                    )
                case .activated(let record):
                    ActivatedCard(
                        record: record,
                        title: "License accepted",
                        note: activatedNote
                    )
                case .idle:
                    idleContent
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            BottomButtons {
                Button("Back") { model.step = .license }
                    .controlSize(.large)
                Spacer()
                Button("Continue") { model.step = .install }
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!model.canContinueFromKey)
            }
        }
    }

    private var activatedNote: String {
        if let switched = model.productNote {
            return "\(switched) Continue to install \(model.appNamesText)."
        }
        return "This Mac is now activated for \(model.selectedProduct.title). Continue to install \(model.appNamesText)."
    }

    @ViewBuilder private var idleContent: some View {
        Text("Choose what you bought, then enter your license code. If the code is for a different option, PhotoForge Setup switches to it for you.")
            .font(.system(size: 13))
            .foregroundColor(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        HStack(alignment: .top, spacing: 10) {
            ForEach(ProductID.allCases, id: \.self) { product in
                ProductChoiceCard(
                    product: product,
                    selected: model.selectedProduct == product,
                    action: { model.selectProduct(product) }
                )
            }
        }
        .allowsHitTesting(!model.isChecking)
        VStack(alignment: .leading, spacing: 8) {
            Text("License code")
                .font(.system(size: 12, weight: .semibold))
            HStack(spacing: 10) {
                TextField("XXXX-XXXX-XXXX-XXXX", text: Binding(
                    get: { model.licenseInput },
                    set: { model.setLicenseInput($0) }
                ))
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 15, design: .monospaced))
                    .frame(width: 260)
                    .disabled(model.isChecking)
                Button(model.isChecking ? "Checking…" : "Activate") { model.activate() }
                    .disabled(model.isChecking || InstallerModel.normalize(model.licenseInput).isEmpty)
            }
            if let error = model.licenseError {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.red)
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
            Text("The code decides which app or bundle gets installed.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(NSColor.controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.25), lineWidth: 1))
        HStack(spacing: 8) {
            Image(systemName: "desktopcomputer")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Text("This Mac: \(DeviceInfo.machineName())  ·  Device ID \(model.deviceID)")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
    }
}

struct ActivatedCard: View {
    let record: ActivationRecord
    let title: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 26))
                    .foregroundColor(.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                    Text(note)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            Divider()
            row("Device ID", record.deviceID)
            row("This Mac", DeviceInfo.machineName())
            row("Activated", DeviceInfo.dateText(record.activatedAt))
            row("License", licenseText)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(NSColor.controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.green.opacity(0.35), lineWidth: 1))
    }

    private var licenseText: String {
        let product = ProductID(rawValue: record.product)
        return (product?.title ?? "PhotoForge") + " · single-Mac license"
    }

    private func row(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(key)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .font(.system(size: 12, weight: .medium))
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Install

struct InstallView: View {
    @EnvironmentObject var model: InstallerModel

    private var isBusy: Bool {
        switch model.installState {
        case .running, .done: return true
        case .ready, .failed: return false
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Installing")
                    .font(.system(size: 24, weight: .bold))
                switch model.installState {
                case .ready:
                    Text("Click Install to place \(model.appNamesText) in your Applications folder. macOS will ask for your password once.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let message = model.installMessage {
                        NoticeBox(text: message, color: Brand.warm)
                    }
                    appList
                case .running:
                    Text("Please wait while PhotoForge Setup installs your apps.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    appList
                    ProgressView(value: min(max(model.progress, 0.02), 1.0))
                        .progressViewStyle(LinearProgressViewStyle())
                        .accentColor(Brand.accent)
                case .done:
                    Text("Finishing up…")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    appList
                    ProgressView(value: 1.0)
                        .progressViewStyle(LinearProgressViewStyle())
                        .accentColor(Brand.accent)
                case .failed(let message):
                    NoticeBox(text: message, color: .red)
                    appList
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            BottomButtons {
                Button("Back") { model.step = .key }
                    .controlSize(.large)
                    .disabled(isBusy)
                Spacer()
                if case .failed = model.installState {
                    Button("Try Again") { model.startInstall() }
                        .controlSize(.large)
                        .keyboardShortcut(.defaultAction)
                } else {
                    Button("Install") { model.startInstall() }
                        .controlSize(.large)
                        .keyboardShortcut(.defaultAction)
                        .disabled(isBusy)
                }
            }
        }
    }

    private var appList: some View {
        VStack(spacing: 10) {
            ForEach(model.appsForProduct) { app in
                InstallRow(app: app, stage: model.stage[app.id] ?? .waiting)
            }
        }
    }
}

struct InstallRow: View {
    let app: BundleApp
    let stage: AppStage

    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: app.icon)
                .resizable()
                .frame(width: 38, height: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.system(size: 14, weight: .semibold))
                Text(stage.label)
                    .font(.system(size: 12))
                    .foregroundColor(stage == .failed ? Color.red : Color.secondary)
            }
            Spacer()
            statusIcon
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(NSColor.controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.25), lineWidth: 1))
    }

    @ViewBuilder private var statusIcon: some View {
        switch stage {
        case .waiting:
            Image(systemName: "circle")
                .foregroundColor(Color.gray.opacity(0.45))
        case .mounting, .copying:
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
        case .done:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(.green)
        case .kept:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(Brand.accent)
        case .failed:
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(.red)
        }
    }
}

// MARK: - Finish

struct FinishView: View {
    @EnvironmentObject var model: InstallerModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Setup Complete")
                    .font(.system(size: 24, weight: .bold))
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.green)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("PhotoForge Setup is done. \(model.appNamesText) \(model.appsForProduct.count > 1 ? "are" : "is") installed and this Mac is activated.")
                            .font(.system(size: 14, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(model.versionListText) \(model.appsForProduct.count > 1 ? "are" : "is") now in your Applications folder. Your license is saved on this Mac.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(NSColor.controlBackgroundColor)))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.green.opacity(0.3), lineWidth: 1))

                NoticeBox(
                    text: "Keep the apps as installed. Do not update, replace, or reinstall them. An update can stop this setup and your license from working.",
                    color: Brand.warm
                )

                HStack(alignment: .top, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Open after setup")
                            .font(.system(size: 12, weight: .semibold))
                        if model.appsForProduct.contains(where: { $0.id == "LightCraft" }) {
                            Toggle("LightCraft", isOn: $model.launchLightCraft)
                                .font(.system(size: 13))
                        }
                        if model.appsForProduct.contains(where: { $0.id == "PhotoCraft" }) {
                            Toggle("PhotoCraft", isOn: $model.launchPhotoCraft)
                                .font(.system(size: 13))
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add to Desktop")
                            .font(.system(size: 12, weight: .semibold))
                        if model.appsForProduct.contains(where: { $0.id == "LightCraft" }) {
                            Toggle("LightCraft", isOn: $model.desktopLightCraft)
                                .font(.system(size: 13))
                        }
                        if model.appsForProduct.contains(where: { $0.id == "PhotoCraft" }) {
                            Toggle("PhotoCraft", isOn: $model.desktopPhotoCraft)
                                .font(.system(size: 13))
                        }
                    }
                    Spacer(minLength: 0)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            BottomButtons {
                Button("Show in Applications") { model.revealInApplications() }
                    .controlSize(.large)
                Spacer()
                Button("Finish") { model.finishSetup() }
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
            }
        }
    }
}
