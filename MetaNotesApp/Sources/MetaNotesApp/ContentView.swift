import SwiftUI
import UniformTypeIdentifiers
import AppKit

private enum AppPalette {
    static let charcoal = Color(red: 0.09, green: 0.10, blue: 0.10)
    static let silver = Color(red: 0.78, green: 0.79, blue: 0.80)
    static let ink = Color(red: 0.11, green: 0.13, blue: 0.13)
    static let orange = Color(red: 0.95, green: 0.42, blue: 0.12)
    static let green = Color(red: 0.43, green: 0.58, blue: 0.43)
    static let coral = Color(red: 0.85, green: 0.31, blue: 0.29)
}

private enum AppMetrics {
    static let lockedWindowSize = AppGeometry.baseWindowSize
    static let shellScale = AppGeometry.nativeScale
    static let windowSize = CGSize(
        width: lockedWindowSize.width * shellScale,
        height: lockedWindowSize.height * shellScale
    )
    static let titleBarHeight = lockedWindowSize.height * 0.11 * shellScale
    static let titleBarHorizontalPadding = lockedWindowSize.width * 0.04 * shellScale

    static func scaled(_ baseValue: CGFloat) -> CGFloat {
        baseValue * shellScale
    }
}

private enum WorkflowActionBarMetrics {
    static func topPadding(for contentWidth: CGFloat) -> CGFloat {
        contentWidth * 0.04
    }

    static func height(for contentWidth: CGFloat) -> CGFloat {
        AppMetrics.scaled(24) + topPadding(for: contentWidth)
    }
}

struct ContentView: View {
    @StateObject private var store = WorkflowStore()
    @StateObject private var windowController = WindowController()
    @State private var isDropTargeted = false

    var body: some View {
        VStack(spacing: 0) {
            titleBar(windowController: windowController)
            workflowSurface
        }
        .frame(width: AppMetrics.windowSize.width, height: AppMetrics.windowSize.height)
        .background(AppPalette.silver)
        .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(10)))
        .overlay {
            RoundedRectangle(cornerRadius: AppMetrics.scaled(10))
                .stroke(Color.white.opacity(0.42), lineWidth: 1)
        }
        .background(WindowConfigurator(windowController: windowController))
    }

    private func titleBar(windowController: WindowController) -> some View {
        ZStack {
            Text("METANOTES")
                .font(.system(size: 10, design: .monospaced))
                .tracking(2)
                .foregroundStyle(Color.white.opacity(0.72))

            NativeTrafficLights(windowController: windowController)
                .frame(width: 48, height: 14, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, AppMetrics.titleBarHorizontalPadding)
        .frame(height: AppMetrics.titleBarHeight)
        .background(AppPalette.charcoal)
    }

    @ViewBuilder
    private var workflowSurface: some View {
        switch store.currentStep {
        case .addFiles, .reviewFiles:
            AddFilesSurface(store: store, isDropTargeted: $isDropTargeted)
        case .columnsAndMapping:
            ColumnsMappingSurface(store: store)
        case .qAndAutoFill:
            QAutoFillSurface(store: store)
        case .generateAndVerify:
            GenerateVerifySurface(store: store)
        case .saveAndExport:
            SaveExportSurface(store: store)
        }
    }
}

@MainActor
private final class WindowController: ObservableObject {
    weak var window: NSWindow?
}

private final class KeyableWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

private struct WorkflowActionBar<Leading: View, Trailing: View, Divider: View>: View {
    @ObservedObject var store: WorkflowStore
    let contentWidth: CGFloat
    let horizontalInset: CGFloat
    let leading: Leading
    let trailing: Trailing
    let divider: Divider

    init(
        store: WorkflowStore,
        contentWidth: CGFloat,
        horizontalInset: CGFloat,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder divider: () -> Divider
    ) {
        self.store = store
        self.contentWidth = contentWidth
        self.horizontalInset = horizontalInset
        self.leading = leading()
        self.trailing = trailing()
        self.divider = divider()
    }

    var body: some View {
        let fullWidth = contentWidth + (horizontalInset * 2)
        let topPadding = WorkflowActionBarMetrics.topPadding(for: contentWidth)
        let height = WorkflowActionBarMetrics.height(for: contentWidth)

        ZStack(alignment: .topLeading) {
            HStack(spacing: 0) {
                leading

                Spacer(minLength: 0)

                trailing
            }
            .padding(.horizontal, horizontalInset)
            .padding(.top, topPadding)
            .frame(width: fullWidth, alignment: .leading)

            ResetControl(store: store)
                .frame(width: fullWidth, height: height, alignment: .center)
                .offset(y: topPadding / 2)

            divider
                .frame(width: fullWidth)
        }
        .frame(width: fullWidth, height: height, alignment: .topLeading)
        .offset(x: -horizontalInset)
    }
}

private struct WindowConfigurator: NSViewRepresentable {
    let windowController: WindowController

    func makeNSView(context: Context) -> WindowConfiguratorView {
        WindowConfiguratorView(windowController: windowController)
    }

    func updateNSView(_ nsView: WindowConfiguratorView, context: Context) {}
}

private final class WindowConfiguratorView: NSView {
    private let windowController: WindowController

    init(windowController: WindowController) {
        self.windowController = windowController
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        windowController.window = window
        if object_getClass(window) != KeyableWindow.self {
            object_setClass(window, KeyableWindow.self)
        }
        window.titleVisibility = .hidden
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.contentView?.wantsLayer = true
        window.contentView?.layer?.cornerRadius = AppMetrics.scaled(10)
        window.contentView?.layer?.masksToBounds = true
        // The custom MetaNotes bar owns the entire shell. Removing the titled
        // Keep the window key-capable while the custom MetaNotes bar owns the
        // visible titlebar surface. The native titlebar remains hidden and
        // transparent below.
        window.styleMask.insert(.titled)
        window.styleMask.insert(.fullSizeContentView)
        window.titlebarAppearsTransparent = true
        window.titlebarSeparatorStyle = .none
        window.standardWindowButton(.closeButton)?.isHidden = true
        window.standardWindowButton(.miniaturizeButton)?.isHidden = true
        window.standardWindowButton(.zoomButton)?.isHidden = true
        window.makeKeyAndOrderFront(nil)
        // AppKit owns shell movement. Workflow rows provide their own drag
        // gestures, so their pointer movement remains local to the content.
        window.isMovable = true
        window.isMovableByWindowBackground = true
    }
}

private struct NativeTrafficLights: View {
    let windowController: WindowController

    var body: some View {
        HStack(spacing: 6) {
            trafficLight(color: .systemRed, label: "Close") {
                windowController.window?.close()
            }

            trafficLight(color: .systemYellow, label: "Minimize") {
                windowController.window?.miniaturize(nil)
            }

            trafficLight(color: .systemGreen, label: "Zoom") {
                windowController.window?.zoom(nil)
            }
        }
        .frame(width: 48, height: 14, alignment: .leading)
    }

    private func trafficLight(
        color: NSColor,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Circle()
                .fill(Color(nsColor: color))
                .frame(width: 12, height: 12)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .help(label)
    }
}

private struct AddFilesSurface: View {
    @ObservedObject var store: WorkflowStore
    @Binding var isDropTargeted: Bool
    @State private var hoveredFileID: String?
    @State private var hoveredRemoveFileID: String?

    var body: some View {
        let geometry = AppGeometry.nativeAddFiles
        let dropZone = AppGeometry.bodyLocalRect(geometry.dropZone)
        let filePanel = AppGeometry.bodyLocalRect(geometry.filePanel)
        let nextPanel = AppGeometry.bodyLocalRect(geometry.nextPanel)

        ZStack(alignment: .topLeading) {
            self.dropZone
                .frame(width: dropZone.width, height: dropZone.height)
                .offset(x: dropZone.minX, y: dropZone.minY)

            self.filePanel(width: filePanel.width, height: filePanel.height)
                .offset(x: filePanel.minX, y: filePanel.minY)

            self.nextPanel(width: nextPanel.width, height: nextPanel.height)
                .offset(x: nextPanel.minX, y: nextPanel.minY)
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .foregroundStyle(AppPalette.ink)
    }

    private var dropZone: some View {
        Button {
            store.presentFileImporter()
        } label: {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(AppPalette.orange.opacity(0.04))
                        .overlay {
                            Circle()
                                .stroke(AppPalette.orange, lineWidth: 1)
                        }
                        .frame(width: AppMetrics.scaled(24), height: AppMetrics.scaled(24))
                    Text("+")
                        .font(.custom("Avenir Next", size: 16).weight(.light))
                        .foregroundStyle(AppPalette.orange)
                }
                .padding(.bottom, AppMetrics.scaled(7))

                Text("Drop source sheets")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(14)))
                    .kerning(AppMetrics.scaled(-0.84))
                    .lineLimit(1)

                Text("CSV")
                    .font(.system(size: 8, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(AppPalette.ink.opacity(0.48))
                    .padding(.top, AppMetrics.scaled(4))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isDropTargeted ? AppPalette.orange.opacity(0.08) : AppPalette.silver)
        .modifier(AnalogPanelMaterial(
            cornerRadius: AppMetrics.scaled(12),
            borderColor: isDropTargeted ? AppPalette.orange : AppPalette.ink.opacity(0.14),
            highlightColor: Color.white.opacity(0.1),
            shadowColor: Color.black.opacity(0.12)
        ))
        .onDrop(of: [UTType.fileURL.identifier], isTargeted: $isDropTargeted) { providers in
            store.handleDrop(providers)
            return true
        }
        .accessibilityLabel("Drop source sheets")
    }

    private func nextPanel(width: CGFloat, height: CGFloat) -> some View {
        let nextButtonEnabled = store.session.sourceFiles.isEmpty
            ? store.currentStep == .addFiles
            : !store.session.hasSourceBlockingIssues && store.canContinue
        let indicatorSize = AppMetrics.scaled(3).rounded()

        return ZStack {
            HStack(spacing: 0) {
                Color.clear
                    .frame(width: width * 0.08)

                DotPattern()
                    .frame(width: width * 0.53, height: height * 0.48)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

            VStack(spacing: AppMetrics.scaled(3)) {
                HStack(spacing: AppMetrics.scaled(4)) {
                    Circle()
                        .fill(nextIndicatorColor)
                        .frame(width: indicatorSize, height: indicatorSize)
                    Circle()
                        .fill(nextIndicatorColor)
                        .frame(width: indicatorSize, height: indicatorSize)
                }

                Button {
                    store.advance()
                } label: {
                    Text("→")
                        .font(.custom("Avenir Next", size: AppMetrics.scaled(11)).weight(.regular))
                        .frame(width: AppMetrics.scaled(30), height: AppMetrics.scaled(30))
                }
                .buttonStyle(NextHardwareButton(isEnabled: nextButtonEnabled))
                .disabled(!nextButtonEnabled)
            }
            .frame(width: AppMetrics.scaled(30))
            .padding(.trailing, AppMetrics.scaled(9))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        }
        .frame(width: width, height: height)
        .background(AppPalette.silver)
        .modifier(AnalogPanelMaterial(
            cornerRadius: AppMetrics.scaled(10),
            borderColor: AppPalette.ink.opacity(0.14),
            highlightColor: Color.white.opacity(0.1),
            shadowColor: Color.black.opacity(0.12)
        ))
        .overlay(alignment: .trailing) {
            AnalogVerticalDivider()
                .frame(height: max(0, height - AppMetrics.scaled(16)))
                .padding(.trailing, width * 0.28)
        }
    }

    private var nextIndicatorColor: Color {
        guard !store.session.sourceFiles.isEmpty else { return AppPalette.orange }

        let allFilesPassed = store.session.sourceFiles.allSatisfy {
            $0.validationState == .passed
        }

        return !store.session.hasSourceBlockingIssues && allFilesPassed
            ? AppPalette.green
            : AppPalette.orange
    }

    private func filePanel(width: CGFloat, height: CGFloat) -> some View {
        let horizontalPadding = width * 0.10
        let verticalPadding = width * 0.12

        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("FILES / \(store.session.sourceFiles.count)")
                    .font(.system(size: 8, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.white.opacity(0.58))

                Spacer()

                if showsInlineReview {
                    Text("INLINE REVIEW")
                        .font(.system(size: 7, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(Color.white.opacity(0.4))
                }
            }

            AnalogDivider(color: Color.white.opacity(0.2))
                .padding(.top, width * 0.13)

            if store.session.sourceFiles.isEmpty {
                Text("No source sheets added")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.42))
                    .frame(maxHeight: .infinity, alignment: .center)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(store.session.sourceFiles) { file in
                            fileRow(file)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }

            if let error = store.lastImportError {
                Text(error)
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(AppPalette.coral)
                    .padding(.top, 10)
            }

            if showsInlineReview {
                reviewDetail
                    .padding(.top, 12)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .foregroundStyle(Color.white)
        .background(AppPalette.charcoal)
        .modifier(AnalogPanelMaterial(
            cornerRadius: AppMetrics.scaled(13),
            borderColor: Color.white.opacity(0.16),
            highlightColor: Color.white.opacity(0.08),
            shadowColor: Color.black.opacity(0.32),
            bottomShadowHeight: AppMetrics.scaled(2),
            outerShadowRadius: AppMetrics.scaled(6),
            outerShadowY: AppMetrics.scaled(6)
        ))
        .frame(width: width, height: height)
    }

    private func fileRow(_ file: SourceFile) -> some View {
        HStack(spacing: AppMetrics.scaled(5)) {
            HStack(spacing: AppMetrics.scaled(5)) {
                Circle()
                    .fill(store.session.selectedSourceFileID == file.id ? AppPalette.orange : .clear)
                    .frame(width: AppMetrics.scaled(4), height: AppMetrics.scaled(4))

                Text(file.displayName)
                    .font(.custom("Menlo", size: AppMetrics.scaled(6)).weight(.light))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .lineLimit(1)
            }

            Button {
                store.removeSourceFile(file)
            } label: {
                Text("×")
                    .font(.custom("Avenir Next", size: 8))
                    .foregroundStyle(
                        hoveredRemoveFileID == file.id
                            ? AppPalette.orange
                            : Color.white.opacity(0.58)
                    )
                    .frame(width: AppMetrics.scaled(7), height: AppMetrics.scaled(7))
            }
            .buttonStyle(.plain)
            .opacity(hoveredFileID == file.id ? 1 : 0)
            .allowsHitTesting(hoveredFileID == file.id)
            .accessibilityHidden(hoveredFileID != file.id)
            .accessibilityLabel("Remove \(file.displayName)")
            .onHover { isHovered in
                hoveredRemoveFileID = isHovered ? file.id : nil
            }

            Spacer(minLength: 0)
            statusIndicator(for: file.validationState)
        }
        .padding(.vertical, AppMetrics.scaled(8))
        .contentShape(Rectangle())
        .onTapGesture {
            store.selectSourceFile(file)
        }
        .background {
            if hoveredFileID == file.id {
                Color.white.opacity(0.07)
            } else {
                Color.clear
            }
        }
        .overlay(alignment: .top) {
            if hoveredFileID == file.id {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 1)
            }
        }
        .overlay(alignment: .bottom) {
            if hoveredFileID == file.id {
                Rectangle()
                    .fill(Color.black.opacity(0.18))
                    .frame(height: 1)
            } else {
                Rectangle()
                    .fill(Color.white.opacity(0.18))
                    .frame(height: 1)
            }
        }
        .onHover { isHovered in
            hoveredFileID = isHovered ? file.id : nil
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(file.displayName)
        .accessibilityValue(file.validationState.rawValue)
    }

    private var showsInlineReview: Bool {
        store.currentStep == .reviewFiles || store.session.hasSourceBlockingIssues
    }

    @ViewBuilder
    private func statusIndicator(for state: FileValidationState) -> some View {
        switch state {
        case .pending, .checking:
            Circle()
                .stroke(state == .checking ? AppPalette.orange : Color.white.opacity(0.4), lineWidth: 1)
                .frame(width: AppMetrics.scaled(8), height: AppMetrics.scaled(8))
        case .passed:
            Circle()
                .fill(AppPalette.green)
                .frame(width: AppMetrics.scaled(8), height: AppMetrics.scaled(8))
                .overlay {
                    Text("✓")
                        .font(.custom("Avenir Next", size: 6).weight(.bold))
                        .foregroundStyle(AppPalette.silver)
                }
        case .blocked:
            Circle()
                .fill(AppPalette.coral)
                .frame(width: AppMetrics.scaled(8), height: AppMetrics.scaled(8))
                .overlay {
                    Text("!")
                        .font(.custom("Avenir Next", size: 6).weight(.bold))
                        .foregroundStyle(AppPalette.ink)
                }
        }
    }

    private var reviewDetail: some View {
        let issues = store.session.validationIssues.filter {
            $0.severity == .blocking
                && ($0.sourceFileID == store.selectedSourceFile?.id || $0.sourceFileID == nil)
        }

        return VStack(alignment: .leading, spacing: 5) {
            Text(store.selectedSourceFile == nil ? "SELECT A FILE TO REVIEW" : "SELECTED FILE")
                .font(.system(size: 7, design: .monospaced))
                .tracking(0.8)
                .foregroundStyle(Color.white.opacity(0.42))

            Text(store.selectedSourceFile?.displayName ?? "Validation boundary ready")
                .font(.system(size: 8, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.72))
                .lineLimit(1)

            Text(store.session.hasSourceBlockingIssues ? "Blocking issue" : "Validation boundary ready")
                .font(.system(size: 7, design: .monospaced))
                .foregroundStyle(store.session.hasSourceBlockingIssues ? AppPalette.coral : Color.white.opacity(0.4))

            if !issues.isEmpty {
                Text("BLOCKING ISSUES / \(issues.count)")
                    .font(.system(size: 7, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(AppPalette.coral)
                    .padding(.top, 5)

                ScrollView {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(issues) { issue in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(issue.message)
                                    .font(.system(size: 7, design: .monospaced))
                                    .foregroundStyle(Color.white.opacity(0.78))
                                    .fixedSize(horizontal: false, vertical: true)

                                if !issue.counterpartSourceFileIDs.isEmpty {
                                    Text("↔ \(issue.counterpartSourceFileIDs.joined(separator: ", "))")
                                        .font(.system(size: 7, design: .monospaced))
                                        .foregroundStyle(Color.white.opacity(0.46))
                                }
                            }
                            .padding(.vertical, 4)
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(Color.white.opacity(0.14))
                                    .frame(height: 1)
                            }
                        }
                    }
                }
                .frame(maxHeight: 76)
                .scrollIndicators(.hidden)
            }
        }
        .padding(.top, 10)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(store.session.hasSourceBlockingIssues ? AppPalette.coral.opacity(0.5) : Color.white.opacity(0.16))
                .frame(height: 1)
        }
    }
}

private struct SaveExportSurface: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        let surface = AppGeometry.bodyLocalRect(AppGeometry.nativeSaveExport)
        let inset = AppGeometry.nativeSaveExportInset
        let contentSize = CGSize(
            width: surface.width - (inset.width * 2),
            height: surface.height - (inset.height * 2)
        )

        return ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(AppPalette.silver)

                ExportBoundary(
                    store: store,
                    contentWidth: contentSize.width,
                    contentHeight: contentSize.height,
                    horizontalInset: inset.width,
                    verticalInset: inset.height
                )
                .frame(width: contentSize.width, height: contentSize.height, alignment: .topLeading)
                .offset(x: inset.width, y: inset.height)
            }
            .frame(width: surface.width, height: surface.height, alignment: .topLeading)
            .modifier(LockedSilverPanelMaterial(cornerRadius: AppMetrics.scaled(13)))
            .offset(x: surface.minX, y: surface.minY)
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .background(AppPalette.silver)
        .foregroundStyle(AppPalette.ink)
    }
}

private struct FoundationSurface: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        let surface = AppGeometry.bodyLocalRect(AppGeometry.nativeColumnsMapping.mappingSurface)
        let contentInset = foundationContentInset

        ZStack(alignment: .topLeading) {
            foundationContent
                .padding(.horizontal, contentInset.width)
                .padding(.vertical, contentInset.height)
                .frame(width: surface.width, height: surface.height)
                .background(AppPalette.silver)
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(13),
                    borderColor: AppPalette.ink.opacity(0.14),
                    highlightColor: Color.white.opacity(0.1),
                    shadowColor: Color.black.opacity(0.12)
                ))
                .offset(x: surface.minX, y: surface.minY)
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .foregroundStyle(AppPalette.ink)
    }

    private var foundationContentInset: CGSize {
        switch store.currentStep {
        case .columnsAndMapping:
            return AppGeometry.nativeColumnsMappingInset
        case .qAndAutoFill:
            return AppGeometry.nativeQAutoFillInset
        case .generateAndVerify:
            return AppGeometry.nativeGenerateVerifyInset
        case .saveAndExport:
            return AppGeometry.nativeSaveExportInset
        case .addFiles, .reviewFiles:
            return .zero
        }
    }

    private var foundationContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("FOUNDATION SURFACE")
                        .font(.system(size: 8, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(AppPalette.ink.opacity(0.52))

                    Text(store.currentStep.title)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(AppPalette.ink)
                }

                Spacer()

                Text(store.currentStep == .qAndAutoFill ? "OPTIONAL INPUT" : "ROUTE READY")
                    .font(.system(size: 8, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(AppPalette.ink.opacity(0.42))
            }

            Divider()
                .padding(.vertical, 26)

            stepContent

            Spacer(minLength: 24)

            Divider()

            HStack {
                Button("← Back") { store.goBack() }
                    .buttonStyle(.plain)
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(AppPalette.ink.opacity(0.52))

                Spacer()

                Button {
                    if store.currentStep == .saveAndExport {
                        store.saveOutput()
                    } else if store.currentStep == .generateAndVerify && store.session.verificationState != .passed {
                        store.generateAndVerify()
                    } else {
                        store.advance()
                    }
                } label: {
                    Text(primaryActionTitle)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                }
                .buttonStyle(PrimaryHardwareButton(isEnabled: primaryActionEnabled))
                .disabled(!primaryActionEnabled)
            }
            .padding(.top, 18)
        }
    }

    private var primaryActionEnabled: Bool {
        if store.currentStep == .saveAndExport {
            return store.canSave
        }
        if store.currentStep == .generateAndVerify && store.session.verificationState != .passed {
            return store.canGenerateAndVerify
        }
        return store.canContinue
    }

    private var primaryActionTitle: String {
        switch store.currentStep {
        case .generateAndVerify:
            return store.session.verificationState == .passed ? "Continue" : "Generate & Verify"
        case .saveAndExport:
            if store.saveState == .saved { return "Saved" }
            if store.saveState.failure?.allowsRetry == true { return "Retry Save" }
            let count = store.session.selectedFormats.count
            return count == 0 ? "Select format" : "Save \(count) file\(count == 1 ? "" : "s")"
        default:
            return "→"
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch store.currentStep {
        case .columnsAndMapping:
            EmptyView()
        case .qAndAutoFill:
            EmptyView()
        case .generateAndVerify:
            EmptyView()
        case .saveAndExport:
            EmptyView()
        case .addFiles, .reviewFiles:
            EmptyView()
        }
    }
}

private struct QAutoFillSurface: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        let surface = AppGeometry.bodyLocalRect(AppGeometry.nativeQAutoFill.surface)
        let inset = AppGeometry.nativeQAutoFillInset
        let contentSize = CGSize(
            width: surface.width - (inset.width * 2),
            height: surface.height - (inset.height * 2)
        )

        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(AppPalette.silver)
                .frame(width: surface.width, height: surface.height)
                .modifier(LockedSilverPanelMaterial(cornerRadius: AppMetrics.scaled(13)))
                .offset(x: surface.minX, y: surface.minY)

            QBoundary(
                store: store,
                contentWidth: contentSize.width,
                contentHeight: contentSize.height,
                horizontalInset: inset.width
            )
            .frame(width: contentSize.width, height: contentSize.height, alignment: .topLeading)
            .offset(x: surface.minX + inset.width, y: surface.minY + inset.height)
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .background(AppPalette.silver)
        .foregroundStyle(AppPalette.ink)
    }
}

private struct GenerateVerifySurface: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        let surface = AppGeometry.bodyLocalRect(AppGeometry.nativeGenerateVerify)
        let inset = AppGeometry.nativeGenerateVerifyInset
        let contentSize = CGSize(
            width: surface.width - (inset.width * 2),
            height: surface.height - (inset.height * 2)
        )

        return ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(AppPalette.silver)

                GenerateVerifyBoundary(
                    store: store,
                    contentWidth: contentSize.width,
                    contentHeight: contentSize.height,
                    horizontalInset: inset.width,
                    verticalInset: inset.height
                )
                .frame(width: contentSize.width, height: contentSize.height, alignment: .topLeading)
                .offset(x: inset.width, y: inset.height)
            }
            .frame(width: surface.width, height: surface.height, alignment: .topLeading)
                .modifier(LockedSilverPanelMaterial(cornerRadius: AppMetrics.scaled(13)))
                .offset(x: surface.minX, y: surface.minY)
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .background(AppPalette.silver)
        .foregroundStyle(AppPalette.ink)
    }
}

private struct GenerateVerifyBoundary: View {
    @ObservedObject var store: WorkflowStore
    let contentWidth: CGFloat
    let contentHeight: CGFloat
    let horizontalInset: CGFloat
    let verticalInset: CGFloat

    private var isVerified: Bool {
        store.session.verificationState == .passed
    }

    private var isBlocked: Bool {
        store.session.verificationState == .blocked || store.session.hasBlockingIssues
    }

    private var blockingIssue: ValidationIssue? {
        (store.session.validationIssues + store.session.outputVerificationIssues)
            .first { $0.severity == .blocking }
    }

    private var sourceValue: String {
        if store.session.hasSourceBlockingIssues { return "Blocked" }
        return isVerified ? "raw / 100%" : "Ready"
    }

    private var rowCountValue: String {
        if isVerified {
            return "\(store.session.generatedOutputRows.count) / \(store.session.preparedSourceRows.count)"
        }
        return isBlocked ? "Not checked" : "Ready"
    }

    private var duplicateValue: String {
        if hasDuplicateIssue { return "Blocked" }
        return isVerified ? "Passed" : "Ready"
    }

    private var sortOrderValue: String {
        if isVerified { return "A–Z / roll / clip" }
        return isBlocked ? "Not checked" : "Ready"
    }

    private var hasDuplicateIssue: Bool {
        (store.session.validationIssues + store.session.outputVerificationIssues)
            .contains {
                $0.severity == .blocking
                    && $0.message.localizedCaseInsensitiveContains("duplicate")
            }
    }

    var body: some View {
        let gap = contentWidth * 0.05
        let availableWidth = contentWidth - gap
        let summaryWidth = availableWidth * AppGeometry.workflowSummaryFraction / 2
        let reportWidth = availableWidth * AppGeometry.workflowReportFraction / 2
        let fullWidth = contentWidth + (horizontalInset * 2)
        let actionBarHeight = WorkflowActionBarMetrics.height(for: contentWidth)
        let contentRegionHeight = max(0, contentHeight - actionBarHeight)

        return VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                HStack(alignment: .top, spacing: gap) {
                    outputSummary(summaryWidth: summaryWidth, gap: gap)
                        .frame(width: summaryWidth, alignment: .leading)

                    verificationPanel(reportWidth: reportWidth)
                        .frame(width: reportWidth, alignment: .leading)
                }
                .padding(.horizontal, horizontalInset)
                .padding(.top, contentWidth * 0.02)
                .padding(.bottom, contentWidth * 0.05)

                GenerateVerifyVerticalGroove()
                    .frame(width: AppMetrics.scaled(2))
                    .frame(height: contentRegionHeight + verticalInset)
                    .offset(x: horizontalInset + summaryWidth + gap, y: -verticalInset)
            }
            .frame(width: fullWidth, height: contentRegionHeight, alignment: .topLeading)
            .offset(x: -horizontalInset)

            actionBar
        }
        .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
    }

    private func outputSummary(summaryWidth: CGFloat, gap: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("OUTPUT FILE")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .padding(.bottom, AppMetrics.scaled(9))

            Text(store.session.outputBaseName)
                .font(.custom("Avenir Next", size: AppMetrics.scaled(17)).weight(.semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, AppMetrics.scaled(8))
                .padding(.vertical, AppMetrics.scaled(5))
                .background(AppPalette.charcoal)
                .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(6), style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: AppMetrics.scaled(6), style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 0) {
                GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.2))
                    .frame(width: horizontalInset + summaryWidth + gap, alignment: .leading)
                    .offset(x: -horizontalInset)

                HStack(spacing: AppMetrics.scaled(12)) {
                    verificationStat(label: "Rows", value: "\(store.session.preparedSourceRows.count)")
                    verificationStat(label: "Columns", value: "\(store.session.outputColumns.count)")
                }
                .padding(.top, contentWidth * 0.1)
            }
            .padding(.top, contentWidth * 0.15)
        }
    }

    private func verificationPanel(reportWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("VERIFICATION")
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .tracking(AppMetrics.scaled(0.6))
                    .foregroundStyle(AppPalette.ink.opacity(0.52))

            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, AppMetrics.scaled(8))
            .overlay(alignment: .bottom) {
                GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.2))
            }

            VStack(spacing: 0) {
                verificationRow(name: "Source values", value: sourceValue)
                verificationRow(name: "Row count", value: rowCountValue)
                verificationRow(name: "Duplicate check", value: duplicateValue)
                verificationRow(name: "Sort order", value: sortOrderValue)
            }
            .padding(.top, AppMetrics.scaled(4))

            if let blockingIssue {
                Text(blockingIssue.message)
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .foregroundStyle(AppPalette.coral)
                    .padding(AppMetrics.scaled(9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppPalette.coral.opacity(0.08))
                    .overlay {
                        RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                            .stroke(AppPalette.coral.opacity(0.4), lineWidth: 1)
                    }
                    .padding(.top, AppMetrics.scaled(8))
            }

        }
        .padding(.top, -contentWidth * 0.02)
        .padding(.leading, reportWidth * 0.08)
    }

    private func verificationStat(label: String, value: String) -> some View {
        VStack(alignment: .center, spacing: AppMetrics.scaled(5)) {
            Text(label.uppercased())
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.4))
                .foregroundStyle(AppPalette.ink.opacity(0.48))

            Text(value)
                .font(.custom("Avenir Next", size: AppMetrics.scaled(14)).weight(.bold))
                .foregroundStyle(AppPalette.orange)
                .frame(width: AppMetrics.scaled(44), height: AppMetrics.scaled(25))
                .background(Color.white.opacity(0.34))
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(3),
                    borderColor: AppPalette.ink.opacity(0.2),
                    highlightColor: Color.white.opacity(0.45),
                    shadowColor: AppPalette.ink.opacity(0.1),
                    bottomShadowHeight: AppMetrics.scaled(1)
                ))
        }
        .frame(width: AppMetrics.scaled(48), alignment: .center)
    }

    private func verificationRow(name: String, value: String) -> some View {
        HStack(spacing: 7) {
            Circle()
                .fill(isVerified ? AppPalette.green : (isBlocked ? AppPalette.coral : AppPalette.ink.opacity(0.28)))
                .frame(width: AppMetrics.scaled(5), height: AppMetrics.scaled(5))
            Text(name)
                .font(.custom("Menlo", size: AppMetrics.scaled(6)))
            Spacer()
            Text(value)
                .font(.custom("Menlo", size: AppMetrics.scaled(6)))
                .foregroundStyle(isVerified ? AppPalette.green : AppPalette.ink.opacity(0.48))
        }
        .frame(minHeight: AppMetrics.scaled(25))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppPalette.ink.opacity(0.12))
                .frame(height: 1)
        }
    }

    private var actionBar: some View {
        let actionEnabled = isVerified ? store.canContinue : store.canGenerateAndVerify

        return WorkflowActionBar(
            store: store,
            contentWidth: contentWidth,
            horizontalInset: horizontalInset
        ) {
                Button {
                    store.goBack()
                } label: {
                    Text("← Q & AUTO-FILL")
                        .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                        .tracking(AppMetrics.scaled(0.4))
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppPalette.ink.opacity(0.52))
        } trailing: {
                Button {
                    if isVerified {
                        store.advance()
                    } else {
                        store.generateAndVerify()
                    }
                } label: {
                    Text(isVerified ? "Continue" : "Generate & Verify")
                        .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                        .tracking(AppMetrics.scaled(0.06))
                        .textCase(.uppercase)
                        .frame(minWidth: AppMetrics.scaled(86), minHeight: AppMetrics.scaled(24))
                }
                .buttonStyle(NextHardwareButton(
                    isEnabled: actionEnabled,
                    minimumWidth: AppMetrics.scaled(86),
                    minimumHeight: AppMetrics.scaled(24)
                ))
                .disabled(!actionEnabled)
        } divider: {
            GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.28))
        }
    }
}

private struct GenerateVerifyHorizontalGroove: View {
    let color: Color

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(color)
                .frame(height: AppMetrics.scaled(1))

            Rectangle()
                .fill(Color.white.opacity(0.34))
                .frame(height: AppMetrics.scaled(1))
        }
        .frame(height: AppMetrics.scaled(2), alignment: .top)
        .frame(maxWidth: .infinity, alignment: .top)
    }
}

private struct GenerateVerifyVerticalGroove: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(AppPalette.ink.opacity(0.2))
                .frame(width: AppMetrics.scaled(1))

            Rectangle()
                .fill(Color.white.opacity(0.34))
                .frame(width: AppMetrics.scaled(1))
        }
        .frame(width: AppMetrics.scaled(2), alignment: .leading)
    }
}

private struct ColumnsMappingSurface: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        let surface = AppGeometry.bodyLocalRect(AppGeometry.nativeColumnsMapping.mappingSurface)
        let horizontalInset = AppGeometry.nativeColumnsMappingInset.width
        let verticalInset = AppGeometry.nativeColumnsMappingInset.height
        let contentSize = CGSize(
            width: surface.width - (horizontalInset * 2),
            height: surface.height - (verticalInset * 2)
        )
        let boundaryOriginY = surface.minY + verticalInset
        let mappingSurfaceBottom = surface.height - verticalInset
        let appBodyBottom = AppGeometry.nativeBody.height - boundaryOriginY

        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(AppPalette.silver)
                .frame(width: surface.width, height: surface.height)
                .modifier(LockedSilverPanelMaterial(cornerRadius: AppMetrics.scaled(13)))
                .offset(x: surface.minX, y: surface.minY)

            ColumnsMappingBoundary(
                store: store,
                contentWidth: contentSize.width,
                contentHeight: contentSize.height,
                horizontalInset: horizontalInset,
                mappingSurfaceBottom: mappingSurfaceBottom,
                appBodyBottom: appBodyBottom
            )
            .frame(width: contentSize.width, height: contentSize.height, alignment: .topLeading)
            .offset(
                x: surface.minX + horizontalInset,
                y: surface.minY + verticalInset
            )
        }
        .frame(
            width: AppGeometry.nativeBody.width,
            height: AppGeometry.nativeBody.height,
            alignment: .topLeading
        )
        .background(AppPalette.silver)
        .foregroundStyle(AppPalette.ink)
    }
}

private struct ColumnsMappingBoundary: View {
    @ObservedObject var store: WorkflowStore
    let contentWidth: CGFloat
    let contentHeight: CGFloat
    let horizontalInset: CGFloat
    let mappingSurfaceBottom: CGFloat
    let appBodyBottom: CGFloat

    @State private var selectedPreset = "Standard Shot Log"
    @State private var selectedPresetID: UUID?
    @State private var presetSaved = false
    @State private var isAddingColumn = false
    @State private var newColumnName = ""
    @State private var newPresetName = ""
    @State private var pendingReplaceName = ""
    @State private var pendingDeletePresetID: UUID?
    @State private var pendingDeletePresetName = ""
    @State private var presetModal: PresetModal?
    @State private var isPresetHovered = false
    @State private var openDropdown: OpenDropdown?
    @State private var draggedColumnID: String?
    @State private var draggedColumnOriginIndex: Int?
    @State private var draggedColumnTranslation: CGFloat = 0
    @State private var hoveredRemoveColumnID: String?
    @State private var hoveredDeletePresetID: UUID?

    private enum OpenDropdown: Equatable {
        case preset
        case source(String)
    }

    private enum PresetModal: Equatable {
        case saveAsNew
        case update
        case replaceExisting
        case delete
    }

    private var sourceHeaderNames: [String] {
        var names: [String] = []
        var seen = Set<String>()

        for header in store.session.sourceHeaders where !header.name.isEmpty {
            if seen.insert(header.name).inserted {
                names.append(header.name)
            }
        }

        return names
    }

    private func isSourceDropdownOpen(for column: OutputColumn) -> Bool {
        openDropdown == .source(column.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            presetControls

            HStack(spacing: AppMetrics.scaled(5)) {
                Color.clear
                    .frame(width: AppMetrics.scaled(13), height: AppMetrics.scaled(5))
                Text("OUTPUT COLUMN")
                    .overlay(alignment: .trailing) {
                        Text(" / \(store.session.outputColumns.count)")
                            .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                            .foregroundStyle(AppPalette.ink.opacity(0.48))
                            .offset(x: AppMetrics.scaled(17))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("SOURCE METADATA")
                    .frame(width: AppGeometry.nativeColumnsMapping.sourceDropField.width, alignment: .leading)
                Color.clear
                    .frame(width: AppMetrics.scaled(10), height: AppMetrics.scaled(5))
            }
            .font(.custom("Menlo", size: AppMetrics.scaled(5)))
            .tracking(AppMetrics.scaled(0.6))
            .foregroundStyle(AppPalette.ink.opacity(0.48))
            .padding(.top, contentWidth * 0.04)
            .padding(.bottom, AppMetrics.scaled(4))

            columnsList

            Spacer(minLength: 0)

            mappingActions
                .anchorPreference(key: MappingDropdownAnchorKey.self, value: .bounds) {
                    ["mappingActions": $0]
                }
        }
        .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
        .coordinateSpace(name: "columnsMappingBoundary")
        .onAppear {
            if selectedPresetID == nil {
                selectedPresetID = store.standardPresetID
            }
            presetSaved = selectedPresetID != store.standardPresetID
        }
        .overlayPreferenceValue(MappingDropdownAnchorKey.self) { anchors in
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    if openDropdown != nil {
                        Color.black.opacity(0.001)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                openDropdown = nil
                            }
                            .frame(width: contentWidth, height: contentHeight)
                            .allowsHitTesting(true)
                            .zIndex(0)
                    }

                    if case .source(let columnID) = openDropdown,
                       let anchor = anchors[columnID],
                       let column = store.session.outputColumns.first(where: { $0.id == columnID }) {
                        let menuTop = proxy[anchor].maxY + AppMetrics.scaled(3)
                        let targetBottom = mappingSurfaceBottom
                            + max(0, appBodyBottom - mappingSurfaceBottom) * 0.5
                        let menuHeight = max(
                            AppMetrics.scaled(80),
                            targetBottom - menuTop
                        )

                        MappingSourceMenu(
                            value: column.sourceHeaderID,
                            options: sourceHeaderNames,
                            width: AppGeometry.nativeColumnsMapping.sourceDropField.width,
                            maxHeight: menuHeight,
                            onSelect: { sourceHeaderName in
                                store.setOutputColumnSource(id: columnID, sourceHeaderName: sourceHeaderName)
                                openDropdown = nil
                            }
                        )
                        .offset(x: proxy[anchor].minX, y: menuTop)
                        .zIndex(10)
                    }

                    if openDropdown == .preset,
                       let anchor = anchors["preset"] {
                        presetMenu
                            .offset(
                                x: proxy[anchor].minX,
                                y: proxy[anchor].maxY + AppMetrics.scaled(3)
                            )
                            .zIndex(10)
                    }
                }
                .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
            }
            .allowsHitTesting(openDropdown != nil)
        }
        .overlay {
            if let presetModal {
                switch presetModal {
                case .saveAsNew:
                    PresetNamePanel(
                        name: $newPresetName,
                        onCancel: cancelPresetModal,
                        onConfirm: confirmSaveAsNew
                    )
                case .update:
                    PresetDecisionPanel(
                        title: "UPDATE PRESET",
                        message: selectedPreset,
                        primaryTitle: "UPDATE",
                        secondaryTitle: "SAVE AS NEW",
                        onPrimary: confirmUpdate,
                        onSecondary: beginSaveAsNew,
                        onCancel: cancelPresetModal
                    )
                case .replaceExisting:
                    PresetDecisionPanel(
                        title: "REPLACE PRESET",
                        message: pendingReplaceName,
                        primaryTitle: "REPLACE",
                        secondaryTitle: "CHOOSE ANOTHER",
                        onPrimary: confirmReplaceExisting,
                        onSecondary: beginSaveAsNew,
                        onCancel: cancelPresetModal
                    )
                case .delete:
                    PresetDecisionPanel(
                        title: "DELETE PRESET",
                        message: pendingDeletePresetName,
                        primaryTitle: "DELETE",
                        secondaryTitle: nil,
                        onPrimary: confirmDeletePreset,
                        onSecondary: nil,
                        onCancel: cancelPresetModal
                    )
                }
            } else if isAddingColumn {
                AddColumnRenamePanel(
                    name: $newColumnName,
                    onCancel: cancelNewColumn,
                    onConfirm: confirmNewColumn
                )
                .allowsHitTesting(true)
                .zIndex(10_000)
            }
        }
    }

    @ViewBuilder
    private var columnsList: some View {
        ScrollView {
            columnRows
        }
        .frame(height: AppMetrics.scaled(165))
        .scrollIndicators(.hidden)
        .coordinateSpace(name: "columnsMappingList")
    }

    @ViewBuilder
    private var columnRows: some View {
        VStack(alignment: .leading, spacing: AppMetrics.scaled(3)) {
            if store.session.outputColumns.isEmpty {
                Text(store.isLoadingTemplate ? "LOADING SHOT LOG TEMPLATE" : "SHOT LOG TEMPLATE UNAVAILABLE")
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .foregroundStyle(store.isLoadingTemplate ? AppPalette.ink.opacity(0.48) : AppPalette.coral)
                    .frame(maxWidth: .infinity, minHeight: AppMetrics.scaled(21), alignment: .leading)
            } else {
                ForEach(store.session.outputColumns) { column in
                    mappingRow(column)
                        .zIndex(isSourceDropdownOpen(for: column) ? 100 : 0)
                }
            }
        }
    }

    private var presetControls: some View {
        let isOpen = openDropdown == .preset

        return HStack(spacing: AppMetrics.scaled(6)) {
            Spacer(minLength: 0)

            Text("PRESET")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.48))

            Button {
                openDropdown = isOpen ? nil : .preset
            } label: {
                HStack(spacing: AppMetrics.scaled(4)) {
                    Text(selectedPreset)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text("⌄")
                        .font(.custom("Avenir Next", size: AppMetrics.scaled(8)))
                        .foregroundStyle(AppPalette.ink.opacity(0.56))
                }
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .padding(.horizontal, AppMetrics.scaled(5))
                .frame(width: AppMetrics.scaled(86), height: AppMetrics.scaled(18), alignment: .leading)
                .background(Color.white.opacity(0.34))
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(3),
                    borderColor: isPresetHovered || isOpen
                        ? AppPalette.orange
                        : AppPalette.ink.opacity(0.18),
                    highlightColor: Color.white.opacity(0.34),
                    shadowColor: AppPalette.ink.opacity(0.1),
                    bottomShadowHeight: 1
                ))
            }
            .buttonStyle(.plain)
            .onHover { isPresetHovered = $0 }
            .frame(width: AppMetrics.scaled(86), height: AppMetrics.scaled(18))
            .anchorPreference(key: MappingDropdownAnchorKey.self, value: .bounds) {
                ["preset": $0]
            }

            Button {
                if selectedPresetID == store.standardPresetID || selectedPresetID == nil {
                    beginSaveAsNew()
                } else {
                    openDropdown = nil
                    presetModal = .update
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(AppPalette.silver)
                        .overlay {
                            Circle()
                                .stroke(AppPalette.ink.opacity(0.18), lineWidth: 1)
                        }
                    Text("▶")
                        .font(.system(size: AppMetrics.scaled(5), weight: .regular))
                        .foregroundStyle(presetSaved ? AppPalette.green : AppPalette.orange)
                        .offset(x: AppMetrics.scaled(0.5))
                }
                .frame(width: AppMetrics.scaled(16), height: AppMetrics.scaled(16))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Save preset")
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func presetOption(_ preset: WorkflowStore.PresetSummary) -> some View {
        HStack(spacing: AppMetrics.scaled(2)) {
            Button {
                selectedPresetID = preset.id
                selectedPreset = preset.name
                store.loadPreset(id: preset.id)
                presetSaved = !preset.isBuiltIn
                openDropdown = nil
            } label: {
                Text(preset.name)
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .foregroundStyle(AppPalette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, AppMetrics.scaled(4))
                    .padding(.leading, AppMetrics.scaled(4))
            }
            .buttonStyle(.plain)

            if !preset.isBuiltIn {
                Button {
                    requestDeletePreset(preset)
                } label: {
                    Text("×")
                        .font(.custom("Avenir Next", size: AppMetrics.scaled(8)))
                        .foregroundStyle(
                            hoveredDeletePresetID == preset.id
                                ? AppPalette.orange
                                : AppPalette.ink.opacity(0.58)
                        )
                        .frame(width: AppMetrics.scaled(10), height: AppMetrics.scaled(10))
                }
                .buttonStyle(.plain)
                .onHover { isHovered in
                    hoveredDeletePresetID = isHovered ? preset.id : nil
                }
                .padding(.trailing, AppMetrics.scaled(3))
            }
        }
        .background(selectedPresetID == preset.id ? AppPalette.orange.opacity(0.14) : Color.clear)
    }

    private var presetMenu: some View {
        VStack(spacing: 1) {
            ForEach(store.availablePresets) { preset in
                presetOption(preset)
            }
        }
        .padding(AppMetrics.scaled(3))
        .frame(width: AppMetrics.scaled(86))
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                    .fill(AppPalette.silver)
                RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                    .stroke(AppPalette.ink.opacity(0.2), lineWidth: 1)
            }
            .shadow(
                color: AppPalette.ink.opacity(0.2),
                radius: AppMetrics.scaled(2),
                y: AppMetrics.scaled(1)
            )
        }
        .compositingGroup()
        .fixedSize(horizontal: false, vertical: true)
    }

    private var mappingActions: some View {
        WorkflowActionBar(
            store: store,
            contentWidth: contentWidth,
            horizontalInset: horizontalInset
        ) {
            Button {
                openDropdown = nil
                newColumnName = ""
                isAddingColumn = true
            } label: {
                HStack(spacing: AppMetrics.scaled(5)) {
                    Circle()
                        .stroke(AppPalette.orange, lineWidth: 1)
                        .overlay {
                            Text("+")
                                .font(.custom("Avenir Next", size: AppMetrics.scaled(10)).weight(.regular))
                                .foregroundStyle(AppPalette.orange)
                        }
                        .frame(width: AppMetrics.scaled(12), height: AppMetrics.scaled(12))

                    Text("ADD NEW COLUMN")
                        .font(.custom("Menlo", size: AppMetrics.scaled(6)))
                        .tracking(AppMetrics.scaled(0.36))
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(AppPalette.ink.opacity(0.72))
        } trailing: {
            Button {
                store.advance()
            } label: {
                Text("→")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(10)).weight(.regular))
                    .frame(width: AppMetrics.scaled(30), height: AppMetrics.scaled(24))
            }
            .buttonStyle(NextHardwareButton(
                isEnabled: store.canContinue,
                minimumWidth: AppMetrics.scaled(30),
                minimumHeight: AppMetrics.scaled(24)
            ))
            .disabled(!store.canContinue)
        } divider: {
            GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.22))
        }
    }

    private func cancelNewColumn() {
        newColumnName = ""
        isAddingColumn = false
    }

    private func beginSaveAsNew() {
        openDropdown = nil
        newPresetName = ""
        presetModal = .saveAsNew
    }

    private func cancelPresetModal() {
        newPresetName = ""
        pendingReplaceName = ""
        pendingDeletePresetID = nil
        pendingDeletePresetName = ""
        presetModal = nil
    }

    private func confirmSaveAsNew() {
        let trimmedName = newPresetName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        if store.preset(named: trimmedName) != nil || trimmedName == "Standard Shot Log" {
            pendingReplaceName = trimmedName
            presetModal = .replaceExisting
            return
        }

        guard let savedPreset = store.savePresetAsNew(named: trimmedName) else { return }
        selectedPresetID = savedPreset.id
        selectedPreset = savedPreset.name
        presetSaved = true
        cancelPresetModal()
    }

    private func confirmUpdate() {
        guard let selectedPresetID,
              selectedPresetID != store.standardPresetID else {
            cancelPresetModal()
            return
        }

        if store.updatePreset(id: selectedPresetID) {
            presetSaved = true
        }
        cancelPresetModal()
    }

    private func confirmReplaceExisting() {
        guard let existingPreset = store.preset(named: pendingReplaceName),
              store.updatePreset(id: existingPreset.id) else {
            cancelPresetModal()
            return
        }

        selectedPresetID = existingPreset.id
        selectedPreset = existingPreset.name
        presetSaved = true
        cancelPresetModal()
    }

    private func requestDeletePreset(_ preset: WorkflowStore.PresetSummary) {
        guard !preset.isBuiltIn else { return }

        openDropdown = nil
        pendingDeletePresetID = preset.id
        pendingDeletePresetName = preset.name
        presetModal = .delete
    }

    private func confirmDeletePreset() {
        guard let pendingDeletePresetID,
              store.deletePreset(id: pendingDeletePresetID) else {
            cancelPresetModal()
            return
        }

        if selectedPresetID == pendingDeletePresetID {
            selectedPresetID = store.standardPresetID
            selectedPreset = "Standard Shot Log"
            store.loadPreset(id: store.standardPresetID)
            presetSaved = false
        }

        cancelPresetModal()
    }

    private func confirmNewColumn() {
        let trimmedName = newColumnName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        store.addOutputColumn(named: trimmedName)
        newColumnName = ""
        isAddingColumn = false
    }

    private func mappingRow(_ column: OutputColumn) -> some View {
        HStack(spacing: 8) {
            MappingDragHandle()
                .frame(width: AppMetrics.scaled(13), height: AppMetrics.scaled(12))
                .contentShape(Rectangle())
                .highPriorityGesture(reorderGesture(for: column), including: .all)

            TextField(
                "Output column",
                text: Binding(
                    get: { store.session.outputColumns.first { $0.id == column.id }?.name ?? "" },
                    set: { store.renameOutputColumn(id: column.id, to: $0) }
                )
            )
            .textFieldStyle(.plain)
            .font(.custom("Menlo", size: AppMetrics.scaled(6)))
            .foregroundStyle(AppPalette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)

            if column.kind == .systemGenerated {
                Text("Auto-filled by MetaNotes")
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .foregroundStyle(AppPalette.ink.opacity(0.48))
                    .frame(width: AppGeometry.nativeColumnsMapping.sourceDropField.width, alignment: .leading)
            } else {
                MappingSourceDropdown(
                    value: column.sourceHeaderID,
                    width: AppGeometry.nativeColumnsMapping.sourceDropField.width,
                    anchorID: column.id,
                    isOpen: Binding(
                        get: { openDropdown == .source(column.id) },
                        set: { isOpen in
                            openDropdown = isOpen ? .source(column.id) : nil
                        }
                    )
                )
            }

            Button {
                store.removeOutputColumn(id: column.id)
            } label: {
                Text("×")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(10)))
                    .foregroundStyle(
                        column.isRemovable
                            ? (hoveredRemoveColumnID == column.id ? AppPalette.orange : AppPalette.ink.opacity(0.64))
                            : AppPalette.ink.opacity(0.22)
                    )
                    .frame(width: AppMetrics.scaled(10), height: AppMetrics.scaled(10))
            }
            .buttonStyle(.plain)
            .disabled(!column.isRemovable)
            .onHover { isHovered in
                hoveredRemoveColumnID = isHovered ? column.id : nil
            }
        }
        .padding(.horizontal, AppMetrics.scaled(4))
        .frame(height: AppMetrics.scaled(21))
        .background {
            RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.48),
                            Color.white.opacity(0.28),
                            AppPalette.ink.opacity(0.14)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(4),
                    borderColor: AppPalette.ink.opacity(0.22),
                    highlightColor: Color.white.opacity(0.54),
                    shadowColor: AppPalette.ink.opacity(0.2),
                    bottomShadowHeight: AppMetrics.scaled(1.3),
                    outerShadowRadius: AppMetrics.scaled(1.2),
                    outerShadowY: AppMetrics.scaled(1)
                ))
                .overlay {
                    RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        .padding(AppMetrics.scaled(1))
                }
        }
        .opacity(draggedColumnID == column.id ? 0.58 : 1)
        .offset(y: draggedColumnID == column.id ? draggedColumnTranslation : 0)
        .scaleEffect(draggedColumnID == column.id ? 1.015 : 1)
        .shadow(
            color: draggedColumnID == column.id ? AppPalette.ink.opacity(0.2) : .clear,
            radius: draggedColumnID == column.id ? AppMetrics.scaled(3) : 0,
            y: draggedColumnID == column.id ? AppMetrics.scaled(2) : 0
        )
        .zIndex(draggedColumnID == column.id ? 2 : 0)
    }

    private func reorderGesture(for column: OutputColumn) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("columnsMappingList"))
            .onChanged { value in
                if draggedColumnID == nil {
                    draggedColumnID = column.id
                    draggedColumnOriginIndex = store.session.outputColumns.firstIndex { $0.id == column.id }
                }

                guard draggedColumnID == column.id,
                      let originIndex = draggedColumnOriginIndex,
                      let currentIndex = store.session.outputColumns.firstIndex(where: { $0.id == column.id }),
                      !store.session.outputColumns.isEmpty else {
                    return
                }

                let rowStride = AppMetrics.scaled(21 + 3)
                let proposedIndex = originIndex + Int((value.translation.height / rowStride).rounded())
                let targetIndex = min(
                    max(proposedIndex, 0),
                    store.session.outputColumns.count - 1
                )

                if targetIndex != currentIndex {
                    let destination = targetIndex > currentIndex ? targetIndex + 1 : targetIndex
                    withAnimation(.easeOut(duration: 0.12)) {
                        store.moveOutputColumn(
                            from: IndexSet(integer: currentIndex),
                            to: destination
                        )
                    }
                }

                draggedColumnTranslation = value.translation.height
                    - CGFloat(targetIndex - originIndex) * rowStride
            }
            .onEnded { _ in
                draggedColumnID = nil
                draggedColumnOriginIndex = nil
                draggedColumnTranslation = 0
            }
    }
}

private struct AddColumnRenamePanel: View {
    @Binding var name: String
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        NameEntryPanel(
            title: "NEW COLUMN",
            placeholder: "Column name",
            name: $name,
            onCancel: onCancel,
            onConfirm: onConfirm
        )
    }
}

private struct PresetNamePanel: View {
    @Binding var name: String
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        NameEntryPanel(
            title: "SAVE PRESET",
            placeholder: "Preset name",
            name: $name,
            onCancel: onCancel,
            onConfirm: onConfirm
        )
    }
}

private struct PresetDecisionPanel: View {
    let title: String
    let message: String
    let primaryTitle: String
    let secondaryTitle: String?
    let onPrimary: () -> Void
    let onSecondary: (() -> Void)?
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.scaled(8)) {
            Text(title)
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))

            Text(message)
                .font(.custom("Menlo", size: AppMetrics.scaled(7)))
                .foregroundStyle(AppPalette.ink)
                .lineLimit(2)

            HStack(spacing: AppMetrics.scaled(6)) {
                Button("CANCEL", action: onCancel)
                Spacer(minLength: 0)
                if let secondaryTitle, let onSecondary {
                    Button(action: onSecondary) {
                        Text(secondaryTitle)
                            .font(.custom("Menlo", size: AppMetrics.scaled(4.8)))
                            .foregroundStyle(AppPalette.ink.opacity(0.76))
                            .padding(.horizontal, AppMetrics.scaled(6))
                            .frame(height: AppMetrics.scaled(20))
                            .background(Color.white.opacity(0.22))
                            .modifier(AnalogPanelMaterial(
                                cornerRadius: AppMetrics.scaled(3),
                                borderColor: AppPalette.ink.opacity(0.24),
                                highlightColor: Color.white.opacity(0.42),
                                shadowColor: AppPalette.ink.opacity(0.12),
                                bottomShadowHeight: AppMetrics.scaled(1)
                            ))
                    }
                    .buttonStyle(.plain)
                }
                Button(action: onPrimary) {
                    Text(primaryTitle)
                        .font(.custom("Menlo", size: AppMetrics.scaled(4.8)))
                        .foregroundStyle(AppPalette.silver)
                        .padding(.horizontal, AppMetrics.scaled(7))
                        .frame(height: AppMetrics.scaled(20))
                        .background(AppPalette.charcoal)
                        .modifier(AnalogPanelMaterial(
                            cornerRadius: AppMetrics.scaled(3),
                            borderColor: AppPalette.ink.opacity(0.32),
                            highlightColor: Color.white.opacity(0.12),
                            shadowColor: AppPalette.ink.opacity(0.28),
                            bottomShadowHeight: AppMetrics.scaled(1),
                            outerShadowRadius: AppMetrics.scaled(1),
                            outerShadowY: AppMetrics.scaled(1)
                        ))
                }
                .buttonStyle(.plain)
            }
            .font(.custom("Menlo", size: AppMetrics.scaled(5)))
            .foregroundStyle(AppPalette.ink.opacity(0.72))
        }
        .padding(AppMetrics.scaled(10))
        .frame(width: AppMetrics.scaled(190))
        .background {
            RoundedRectangle(cornerRadius: AppMetrics.scaled(6))
                .fill(AppPalette.silver)
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(6),
                    borderColor: AppPalette.ink.opacity(0.22),
                    highlightColor: Color.white.opacity(0.52),
                    shadowColor: AppPalette.ink.opacity(0.22),
                    bottomShadowHeight: AppMetrics.scaled(2),
                    outerShadowRadius: AppMetrics.scaled(4),
                    outerShadowY: AppMetrics.scaled(2)
                ))
        }
    }
}

private struct NameEntryPanel: View {
    let title: String
    let placeholder: String
    @Binding var name: String
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppMetrics.scaled(7)) {
            Text(title)
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))

            AutoFocusTextField(
                text: $name,
                placeholder: placeholder,
                onSubmit: onConfirm
            )
                .padding(.horizontal, AppMetrics.scaled(6))
                .frame(maxWidth: .infinity)
                .frame(height: AppMetrics.scaled(22))
                .background(Color.white.opacity(0.32))
                .overlay {
                    RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                        .stroke(AppPalette.orange, lineWidth: 1)
                }

            HStack(spacing: AppMetrics.scaled(6)) {
                Button("CANCEL", action: onCancel)
                Spacer(minLength: 0)
                Button("CONFIRM", action: onConfirm)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .font(.custom("Menlo", size: AppMetrics.scaled(5)))
            .buttonStyle(.plain)
            .foregroundStyle(AppPalette.ink.opacity(0.72))
        }
        .padding(AppMetrics.scaled(10))
        .frame(width: AppMetrics.scaled(190))
        .background {
            RoundedRectangle(cornerRadius: AppMetrics.scaled(6))
                .fill(AppPalette.silver)
                .modifier(AnalogPanelMaterial(
                    cornerRadius: AppMetrics.scaled(6),
                    borderColor: AppPalette.ink.opacity(0.22),
                    highlightColor: Color.white.opacity(0.52),
                    shadowColor: AppPalette.ink.opacity(0.22),
                    bottomShadowHeight: AppMetrics.scaled(2),
                    outerShadowRadius: AppMetrics.scaled(4),
                    outerShadowY: AppMetrics.scaled(2)
                ))
        }
    }
}

private struct AutoFocusTextField: NSViewRepresentable {
    @Binding var text: String
    let placeholder: String
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> FocusedTextField {
        let textField = FocusedTextField()
        textField.delegate = context.coordinator
        textField.stringValue = text
        textField.placeholderString = placeholder
        textField.isEditable = true
        textField.isSelectable = true
        textField.isEnabled = true
        textField.usesSingleLineMode = true
        textField.lineBreakMode = .byClipping
        textField.isBordered = false
        textField.drawsBackground = false
        textField.focusRingType = .none
        textField.font = NSFont(name: "Menlo", size: AppMetrics.scaled(7))
        textField.textColor = NSColor(
            calibratedRed: 0.11,
            green: 0.13,
            blue: 0.13,
            alpha: 1
        )
        return textField
    }

    func updateNSView(_ nsView: FocusedTextField, context: Context) {
        context.coordinator.parent = self

        if nsView.stringValue != text {
            nsView.stringValue = text
        }

        nsView.requestFirstResponderIfNeeded()
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: AutoFocusTextField

        init(_ parent: AutoFocusTextField) {
            self.parent = parent
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let textField = notification.object as? NSTextField else { return }
            parent.text = textField.stringValue
        }

        func control(
            _ control: NSControl,
            textView: NSTextView,
            doCommandBy commandSelector: Selector
        ) -> Bool {
            guard commandSelector == #selector(NSResponder.insertNewline(_:)) else {
                return false
            }

            parent.onSubmit()
            return true
        }
    }
}

private final class FocusedTextField: NSTextField {
    private var hasRequestedFirstResponder = false

    override var acceptsFirstResponder: Bool { true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        requestFirstResponderIfNeeded()
    }

    override func mouseDown(with event: NSEvent) {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKey()
        window?.makeFirstResponder(self)
        super.mouseDown(with: event)
    }

    func requestFirstResponderIfNeeded() {
        guard !hasRequestedFirstResponder, window != nil else { return }

        DispatchQueue.main.async { [weak self] in
            guard let self, let window = self.window else { return }
            NSApp.activate(ignoringOtherApps: true)
            window.makeKey()
            self.hasRequestedFirstResponder = window.makeFirstResponder(self)
            if self.hasRequestedFirstResponder,
               let editor = self.currentEditor() as? NSTextView {
                let end = editor.string.count
                editor.setSelectedRange(NSRange(location: end, length: 0))
            }
        }
    }
}

private struct MappingSourceDropdown: View {
    let value: String?
    let width: CGFloat
    let anchorID: String
    @Binding var isOpen: Bool

    @State private var isHovered = false

    private var fieldHeight: CGFloat { AppMetrics.scaled(13) }

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: AppMetrics.scaled(4)) {
                Text(value ?? "Select source metadata")
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .foregroundStyle(AppPalette.ink.opacity(0.82))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 0)

                Text("⌄")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(8)))
                    .foregroundStyle(AppPalette.ink.opacity(0.56))
            }
            .padding(.horizontal, AppMetrics.scaled(4))
            .frame(width: width, height: fieldHeight, alignment: .leading)
            .background(Color.white.opacity(0.34))
            .overlay {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(2))
                    .stroke(
                        isHovered || isOpen
                            ? AppPalette.orange
                            : AppPalette.ink.opacity(0.18),
                        lineWidth: 1
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(2))
                    .stroke(Color.white.opacity(0.28), lineWidth: 1)
                    .padding(AppMetrics.scaled(1))
            }
            .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(2)))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .frame(width: width, height: fieldHeight, alignment: .topLeading)
        .zIndex(isOpen ? 1000 : 0)
        .anchorPreference(key: MappingDropdownAnchorKey.self, value: .bounds) {
            [anchorID: $0]
        }
    }
}

private struct MappingDropdownAnchorKey: PreferenceKey {
    static let defaultValue: [String: Anchor<CGRect>] = [:]

    static func reduce(
        value: inout [String: Anchor<CGRect>],
        nextValue: () -> [String: Anchor<CGRect>]
    ) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private struct MappingSourceMenu: View {
    let value: String?
    let options: [String]
    let width: CGFloat
    let maxHeight: CGFloat
    let onSelect: (String?) -> Void

    @State private var hoveredOption: String?

    var body: some View {
        ScrollView(.vertical) {
            VStack(spacing: 1) {
                optionButton("Select source metadata", value: nil)
                ForEach(options, id: \.self) { option in
                    optionButton(option, value: option)
                }
            }
        }
        .padding(AppMetrics.scaled(3))
        .frame(width: width)
        .frame(maxHeight: maxHeight)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                    .fill(AppPalette.silver)
                RoundedRectangle(cornerRadius: AppMetrics.scaled(4))
                    .stroke(AppPalette.ink.opacity(0.2), lineWidth: 1)
            }
            .shadow(
                    color: AppPalette.ink.opacity(0.2),
                    radius: AppMetrics.scaled(2),
                    y: AppMetrics.scaled(1)
                )
        }
        .contentShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(4)))
        .compositingGroup()
        .allowsHitTesting(true)
        .zIndex(1000)
    }

    private func optionButton(_ title: String, value: String?) -> some View {
        Button {
            onSelect(value)
        } label: {
            Text(title)
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .foregroundStyle(AppPalette.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, AppMetrics.scaled(4))
                .padding(.horizontal, AppMetrics.scaled(4))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background {
            RoundedRectangle(cornerRadius: AppMetrics.scaled(2))
                .fill(hoveredOption == title ? AppPalette.orange.opacity(0.14) : Color.clear)
                .overlay {
                    RoundedRectangle(cornerRadius: AppMetrics.scaled(2))
                        .stroke(hoveredOption == title ? AppPalette.orange : Color.clear, lineWidth: 1)
                }
        }
        .onHover { isHovered in
            hoveredOption = isHovered ? title : nil
        }
    }
}

private struct MappingDragHandle: View {
    var body: some View {
        Canvas { context, size in
            let radius = AppMetrics.scaled(1)
            let xPositions = [size.width * 0.32, size.width * 0.68]
            let yPositions = [size.height * 0.18, size.height * 0.5, size.height * 0.82]

            for x in xPositions {
                for y in yPositions {
                    let dot = CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(Path(ellipseIn: dot), with: .color(AppPalette.ink.opacity(0.62)))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct FoundationMessage: View {
    let title: String
    let detail: String
    let state: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))

            Text(detail)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(AppPalette.ink.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)

            Text(state.uppercased())
                .font(.system(size: 8, design: .monospaced))
                .tracking(0.8)
                .foregroundStyle(AppPalette.orange)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.16))
        .overlay {
            RoundedRectangle(cornerRadius: 7)
                .stroke(AppPalette.ink.opacity(0.14), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }
}

private struct QBoundary: View {
    @ObservedObject var store: WorkflowStore
    let contentWidth: CGFloat
    let contentHeight: CGFloat
    let horizontalInset: CGFloat
    @FocusState private var isQFieldFocused: Bool

    private var autoFillValues: (cameraName: String, cameraAngle: String) {
        guard let configuration = store.session.validationConfiguration else {
            return ("—", "—")
        }

        var cameraNames: [String] = []
        var cameraAngles: [String] = []
        var seenCameraNames = Set<String>()
        var seenCameraAngles = Set<String>()

        for row in store.session.preparedSourceRows {
            guard
                let header = store.session.sourceHeaders.first(where: {
                    $0.sheetID == row.sheetID && $0.name == configuration.clipNameHeaderName
                }),
                row.values.indices.contains(header.columnIndex)
            else {
                continue
            }

            let values = CameraAutoFillRule.values(for: row.values[header.columnIndex])

            if let cameraName = values.cameraName, seenCameraNames.insert(cameraName).inserted {
                cameraNames.append(cameraName)
            }
            if let cameraAngle = values.cameraAngle, seenCameraAngles.insert(cameraAngle).inserted {
                cameraAngles.append(cameraAngle)
            }
        }

        return (
            cameraNames.isEmpty ? "—" : cameraNames.joined(separator: " / "),
            cameraAngles.isEmpty ? "—" : cameraAngles.joined(separator: " / ")
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            ZStack(alignment: .topLeading) {
                HStack(alignment: .top, spacing: contentWidth * 0.05) {
                    qEntry
                        .frame(maxWidth: .infinity, alignment: .leading)

                    autoFillPanel
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, contentWidth * 0.065)

                AnalogVerticalGroove()
                    .frame(width: AppMetrics.scaled(2))
                    .frame(maxHeight: .infinity)
                    .offset(x: (contentWidth + (contentWidth * 0.05)) / 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            actionBar
        }
        .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: AppMetrics.scaled(4)) {
                Text("SESSION INPUT")
                    .font(.custom("Menlo", size: AppMetrics.scaled(6)))
                    .tracking(AppMetrics.scaled(0.8))
                    .foregroundStyle(AppPalette.ink.opacity(0.52))

                Text("Q & Auto-fill")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(11)).weight(.regular))
                    .foregroundStyle(AppPalette.ink)
            }

            Spacer(minLength: 0)

            Text("OUTPUT ROWS / \(store.session.preparedSourceRows.count)")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .padding(.top, AppMetrics.scaled(6))
        }
        .padding(.bottom, contentWidth * 0.05)
        .overlay(alignment: .bottom) {
            AnalogDivider(color: AppPalette.ink.opacity(0.2))
                .frame(width: contentWidth + (horizontalInset * 2))
        }
    }

    private var qEntry: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Q VALUE")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .padding(.bottom, AppMetrics.scaled(8))

            HStack(spacing: AppMetrics.scaled(7)) {
                Text("Q")
                    .font(.custom("Menlo", size: AppMetrics.scaled(15)).weight(.semibold))
                    .foregroundStyle(AppPalette.orange)

                TextField("00", text: qBinding)
                    .textFieldStyle(.plain)
                    .font(.custom("Menlo", size: AppMetrics.scaled(15)).weight(.medium))
                    .foregroundStyle(AppPalette.silver)
                    .accentColor(AppPalette.orange)
                    .focused($isQFieldFocused)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, AppMetrics.scaled(8))
            .frame(height: AppMetrics.scaled(32), alignment: .leading)
            .background(AppPalette.charcoal)
            .overlay {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                    .stroke(AppPalette.silver.opacity(0.22), lineWidth: 1)
            }
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 1)
                    .padding(.horizontal, AppMetrics.scaled(2))
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.black.opacity(0.28))
                    .frame(height: 1)
                    .padding(.horizontal, AppMetrics.scaled(2))
            }
            .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(3)))
            .shadow(
                color: Color.black.opacity(0.2),
                radius: AppMetrics.scaled(1.2),
                y: AppMetrics.scaled(1)
            )

            QGrille()
                .frame(width: AppMetrics.scaled(58), height: AppMetrics.scaled(32))
                .padding(.top, contentWidth * 0.16)
        }
    }

    private var autoFillPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("AUTO-FILLED BY METANOTES")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .padding(.bottom, AppMetrics.scaled(8))

            autoFillRow(name: "Camera Name", value: autoFillValues.cameraName)
            autoFillRow(name: "Camera Angle", value: autoFillValues.cameraAngle)
        }
        .padding(.leading, contentWidth * 0.05)
    }

    private func autoFillRow(name: String, value: String) -> some View {
        HStack(spacing: AppMetrics.scaled(5)) {
            HStack(spacing: AppMetrics.scaled(5)) {
                Circle()
                    .fill(AppPalette.green)
                    .frame(width: AppMetrics.scaled(5), height: AppMetrics.scaled(5))

                Text(name)
                    .font(.custom("Menlo", size: AppMetrics.scaled(6)))
                    .foregroundStyle(AppPalette.ink)
                    .lineLimit(1)
            }

            Spacer(minLength: AppMetrics.scaled(8))

            Text(value)
                .font(.custom("Menlo", size: AppMetrics.scaled(6)).weight(.semibold))
                .foregroundStyle(AppPalette.green)
                .lineLimit(1)
        }
        .frame(minHeight: AppMetrics.scaled(25), alignment: .center)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppPalette.ink.opacity(0.14))
                .frame(height: 1)
        }
    }

    private var actionBar: some View {
        WorkflowActionBar(
            store: store,
            contentWidth: contentWidth,
            horizontalInset: horizontalInset
        ) {
            Button {
                store.goBack()
            } label: {
                Text("← COLUMNS & MAPPING")
                    .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                    .tracking(AppMetrics.scaled(0.4))
            }
            .buttonStyle(.plain)
            .foregroundStyle(AppPalette.ink.opacity(0.52))
        } trailing: {
            Button {
                store.advance()
            } label: {
                Text("→")
                    .font(.custom("Avenir Next", size: AppMetrics.scaled(10)).weight(.regular))
                    .frame(width: AppMetrics.scaled(30), height: AppMetrics.scaled(24))
            }
            .buttonStyle(NextHardwareButton(
                isEnabled: store.canContinue,
                minimumWidth: AppMetrics.scaled(30),
                minimumHeight: AppMetrics.scaled(24)
            ))
            .disabled(!store.canContinue)
        } divider: {
            GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.28))
        }
    }

    private var qBinding: Binding<String> {
        Binding(
            get: { store.session.qValue ?? "00" },
            set: { store.setQValue($0) }
        )
    }
}

private struct ExportBoundary: View {
    @ObservedObject var store: WorkflowStore
    let contentWidth: CGFloat
    let contentHeight: CGFloat
    let horizontalInset: CGFloat
    let verticalInset: CGFloat

    @State private var hoveredFormat: OutputFormat?

    private var isSaved: Bool {
        store.saveState == .saved
    }

    private var selectedCount: Int {
        store.session.selectedFormats.count
    }

    private var actionEnabled: Bool {
        store.canSave
    }

    var body: some View {
        let gap = contentWidth * 0.05
        let availableWidth = contentWidth - gap
        let summaryWidth = availableWidth * AppGeometry.workflowSummaryFraction / 2
        let panelWidth = availableWidth * AppGeometry.workflowReportFraction / 2
        let fullWidth = contentWidth + (horizontalInset * 2)
        let actionBarHeight = WorkflowActionBarMetrics.height(for: contentWidth)
        let contentRegionHeight = max(0, contentHeight - actionBarHeight)

        return VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                HStack(alignment: .top, spacing: gap) {
                    exportSummary
                        .frame(width: summaryWidth, alignment: .leading)

                    exportPanel(panelWidth: panelWidth)
                        .frame(width: panelWidth, alignment: .leading)
                }
                .padding(.horizontal, horizontalInset)
                .padding(.top, contentWidth * 0.02)
                .padding(.bottom, contentWidth * 0.05)

                GenerateVerifyVerticalGroove()
                    .frame(width: AppMetrics.scaled(2))
                    .frame(height: contentRegionHeight + verticalInset)
                    .offset(x: horizontalInset + summaryWidth + gap, y: -verticalInset)
            }
            .frame(width: fullWidth, height: contentRegionHeight, alignment: .topLeading)
            .offset(x: -horizontalInset)

            WorkflowActionBar(
                store: store,
                contentWidth: contentWidth,
                horizontalInset: horizontalInset
            ) {
                Button {
                    store.goBack()
                } label: {
                    Text("← GENERATE & VERIFY")
                        .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                        .tracking(AppMetrics.scaled(0.4))
                }
                .buttonStyle(.plain)
                .foregroundStyle(AppPalette.ink.opacity(0.52))
            } trailing: {
                Button {
                    guard store.chooseDestination() else { return }
                    store.saveOutput()
                } label: {
                    Text("DESTINATION")
                        .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                        .tracking(AppMetrics.scaled(0.06))
                        .textCase(.uppercase)
                        .frame(minWidth: AppMetrics.scaled(86), minHeight: AppMetrics.scaled(24))
                }
                .buttonStyle(NextHardwareButton(
                    isEnabled: actionEnabled,
                    minimumWidth: AppMetrics.scaled(86),
                    minimumHeight: AppMetrics.scaled(24)
                ))
                .disabled(!actionEnabled)
            } divider: {
                GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.28))
            }
        }
        .frame(width: contentWidth, height: contentHeight, alignment: .topLeading)
    }

    private var exportSummary: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("VERIFIED OUTPUT")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .padding(.bottom, AppMetrics.scaled(9))

            Text(store.session.outputBaseName)
                .font(.custom("Avenir Next", size: AppMetrics.scaled(17)).weight(.semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, AppMetrics.scaled(8))
                .padding(.vertical, AppMetrics.scaled(5))
                .background(AppPalette.charcoal)
                .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(6), style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: AppMetrics.scaled(6), style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                }

            Text(saveStatusText)
                .font(.custom("Menlo", size: AppMetrics.scaled(6)))
                .tracking(AppMetrics.scaled(0.4))
                .foregroundStyle(saveStatusColor)
                .textCase(.uppercase)
                .padding(.top, AppMetrics.scaled(8))
        }
    }

    private var saveStatusText: String {
        if isSaved { return "Saved \(store.savedOutputURLs.count) file\(store.savedOutputURLs.count == 1 ? "" : "s")" }
        if let failure = store.saveState.failure { return failure.title }
        if let error = store.lastSaveError { return error }
        return "Ready to save"
    }

    private var saveStatusColor: Color {
        if isSaved { return AppPalette.green }
        if store.saveState.failure != nil || store.lastSaveError != nil { return AppPalette.coral }
        return AppPalette.ink.opacity(0.52)
    }

    private func exportPanel(panelWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("SAVE FORMATS")
                .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                .tracking(AppMetrics.scaled(0.6))
                .foregroundStyle(AppPalette.ink.opacity(0.52))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, AppMetrics.scaled(8))
                .overlay(alignment: .bottom) {
                    GenerateVerifyHorizontalGroove(color: AppPalette.ink.opacity(0.2))
                }

            VStack(spacing: AppMetrics.scaled(6)) {
                ForEach(OutputFormat.allCases) { format in
                    formatOption(format)
                }
            }
            .padding(.top, AppMetrics.scaled(10))

        }
        .padding(.leading, panelWidth * 0.08)
    }

    private func formatOption(_ format: OutputFormat) -> some View {
        let isSelected = store.session.selectedFormats.contains(format)
        let isHovered = hoveredFormat == format

        return Button {
            store.toggleFormat(format)
        } label: {
            HStack(spacing: AppMetrics.scaled(7)) {
                Circle()
                    .fill(isSelected ? AppPalette.orange : .clear)
                    .frame(width: AppMetrics.scaled(6), height: AppMetrics.scaled(6))
                    .overlay {
                        Circle()
                            .stroke(AppPalette.orange, lineWidth: 1)
                    }

                VStack(alignment: .leading, spacing: AppMetrics.scaled(3)) {
                    Text(format.rawValue)
                        .font(.custom("Menlo", size: AppMetrics.scaled(7)).weight(.semibold))
                        .foregroundStyle(AppPalette.ink)

                    Text(format.filename(baseName: store.session.outputBaseName))
                        .font(.custom("Menlo", size: AppMetrics.scaled(5)))
                        .foregroundStyle(AppPalette.ink.opacity(0.52))
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, AppMetrics.scaled(8))
            .frame(maxWidth: .infinity, minHeight: AppMetrics.scaled(29), alignment: .leading)
        }
        .buttonStyle(.plain)
        .background(isSelected ? AppPalette.orange.opacity(0.08) : Color.white.opacity(0.2))
        .modifier(AnalogPanelMaterial(
            cornerRadius: AppMetrics.scaled(3),
            borderColor: isSelected || isHovered
                ? AppPalette.orange.opacity(0.7)
                : AppPalette.ink.opacity(0.16),
            highlightColor: Color.white.opacity(0.32),
            shadowColor: AppPalette.ink.opacity(0.06),
            bottomShadowHeight: AppMetrics.scaled(1)
        ))
        .onHover { isHovered in
            hoveredFormat = isHovered ? format : nil
        }
    }
}

private struct LockedSilverPanelMaterial: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let surfaceShape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .clipShape(surfaceShape)
            .overlay {
                surfaceShape
                    .stroke(AppPalette.ink.opacity(0.16), lineWidth: 1)
            }
            .overlay {
                surfaceShape
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.38),
                                Color.white.opacity(0.12),
                                AppPalette.ink.opacity(0.12)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(
                color: AppPalette.ink.opacity(0.18),
                radius: AppMetrics.scaled(3.5),
                y: AppMetrics.scaled(2)
            )
    }
}

private struct AnalogPanelMaterial: ViewModifier {
    let cornerRadius: CGFloat
    let borderColor: Color
    let highlightColor: Color
    let shadowColor: Color
    let bottomShadowHeight: CGFloat
    let outerShadowRadius: CGFloat
    let outerShadowY: CGFloat

    init(
        cornerRadius: CGFloat,
        borderColor: Color,
        highlightColor: Color,
        shadowColor: Color,
        bottomShadowHeight: CGFloat = 1,
        outerShadowRadius: CGFloat = 0,
        outerShadowY: CGFloat = 0
    ) {
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.highlightColor = highlightColor
        self.shadowColor = shadowColor
        self.bottomShadowHeight = bottomShadowHeight
        self.outerShadowRadius = outerShadowRadius
        self.outerShadowY = outerShadowY
    }

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: 1)
            }
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(highlightColor)
                    .frame(height: 1)
                    .padding(.horizontal, cornerRadius)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(shadowColor)
                    .frame(height: bottomShadowHeight)
                    .padding(.horizontal, cornerRadius)
            }
            .shadow(color: outerShadowRadius > 0 ? shadowColor : .clear, radius: outerShadowRadius, y: outerShadowY)
    }
}

private struct AnalogDivider: View {
    let color: Color

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1)

            Rectangle()
                .fill(color)
                .frame(height: 1)
        }
        .frame(height: 2, alignment: .top)
        .frame(maxWidth: .infinity, alignment: .top)
    }
}

private struct AnalogVerticalDivider: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 1)

            Rectangle()
                .fill(AppPalette.ink.opacity(0.14))
                .frame(width: 1)
        }
    }
}

private struct AnalogVerticalGroove: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 1)

            Rectangle()
                .fill(AppPalette.ink.opacity(0.18))
                .frame(width: 1)
        }
        .frame(width: AppMetrics.scaled(2), alignment: .leading)
    }
}

private struct DotPattern: View {
    var body: some View {
        Canvas { context, size in
            let spacing = AppMetrics.scaled(4)
            let radius = AppMetrics.scaled(1.25)
            let firstCenter = spacing / 2
            let lastCenter = max(firstCenter, size.width - radius)
            let lastRow = max(firstCenter, size.height - radius)

            for y in stride(from: firstCenter, through: lastRow, by: spacing) {
                for x in stride(from: firstCenter, through: lastCenter, by: spacing) {
                    let dot = CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(Path(ellipseIn: dot), with: .color(AppPalette.ink.opacity(0.78)))
                }
            }
        }
        .opacity(0.72)
        .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(4)))
    }
}

private struct QGrille: View {
    var body: some View {
        Canvas { context, size in
            let spacing = AppMetrics.scaled(7)
            let radius = AppMetrics.scaled(1.15)
            let firstCenter = radius

            for y in stride(from: firstCenter, through: size.height - radius, by: spacing) {
                for x in stride(from: firstCenter, through: size.width - radius, by: spacing) {
                    let dot = CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    context.fill(Path(ellipseIn: dot), with: .color(AppPalette.ink.opacity(0.72)))
                }
            }
        }
        .opacity(0.32)
        .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(3)))
    }
}

private struct ResetControl: View {
    @ObservedObject var store: WorkflowStore

    var body: some View {
        Button {
            store.resetWorkflow()
        } label: {
            Text("↺")
                .font(.custom("Avenir Next", size: AppMetrics.scaled(11)).weight(.regular))
                .frame(width: AppMetrics.scaled(22), height: AppMetrics.scaled(22))
        }
        .buttonStyle(ResetHardwareButton())
        .accessibilityLabel("Reset workflow")
        .help("Reset workflow")
    }
}

private struct ResetHardwareButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(configuration.isPressed ? AppPalette.orange : AppPalette.ink.opacity(0.7))
            .background(AppPalette.silver)
            .overlay {
                Circle()
                    .stroke(AppPalette.ink.opacity(0.24), lineWidth: 1)
            }
            .overlay {
                Circle()
                    .stroke(Color.white.opacity(0.38), lineWidth: 1)
                    .padding(AppMetrics.scaled(1))
            }
            .clipShape(Circle())
            .shadow(
                color: AppPalette.ink.opacity(0.12),
                radius: AppMetrics.scaled(1),
                y: AppMetrics.scaled(1)
            )
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}

private struct FlatHardwareButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 8, design: .monospaced))
            .textCase(.uppercase)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .foregroundStyle(configuration.isPressed ? AppPalette.orange : AppPalette.ink.opacity(0.78))
            .background(Color.white.opacity(configuration.isPressed ? 0.24 : 0.34))
            .overlay {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(AppPalette.ink.opacity(0.22), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

private struct MappingContinueButton: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? AppPalette.ink : AppPalette.ink.opacity(0.28))
            .background(AppPalette.silver.opacity(isEnabled ? 1 : 0.7))
            .overlay {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                    .stroke(
                        isEnabled ? AppPalette.ink.opacity(0.3) : AppPalette.ink.opacity(0.12),
                        lineWidth: 1
                    )
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                    .stroke(Color.white.opacity(isEnabled ? 0.38 : 0.18), lineWidth: 1)
                    .padding(.horizontal, AppMetrics.scaled(1))
            }
            .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(3)))
            .shadow(
                color: AppPalette.ink.opacity(isEnabled ? 0.12 : 0.06),
                radius: AppMetrics.scaled(1),
                y: AppMetrics.scaled(1)
            )
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}

private struct PrimaryHardwareButton: ButtonStyle {
    let isEnabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? AppPalette.ink : AppPalette.ink.opacity(0.28))
            .background(isEnabled ? AppPalette.silver : AppPalette.silver.opacity(0.7))
            .overlay {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isEnabled ? AppPalette.ink.opacity(0.28) : AppPalette.ink.opacity(0.12), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .frame(minWidth: AppMetrics.scaled(30), minHeight: AppMetrics.scaled(30))
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}

private struct NextHardwareButton: ButtonStyle {
    let isEnabled: Bool
    let minimumWidth: CGFloat
    let minimumHeight: CGFloat

    init(isEnabled: Bool, minimumWidth: CGFloat = 30, minimumHeight: CGFloat = 30) {
        self.isEnabled = isEnabled
        self.minimumWidth = minimumWidth
        self.minimumHeight = minimumHeight
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? AppPalette.ink.opacity(0.78) : AppPalette.ink.opacity(0.28))
            .background(AppPalette.silver)
            .overlay {
                RoundedRectangle(cornerRadius: AppMetrics.scaled(3))
                    .stroke(
                        isEnabled
                            ? AppPalette.ink.opacity(0.24)
                            : AppPalette.ink.opacity(0.16),
                        lineWidth: 1
                    )
            }
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color.white.opacity(isEnabled ? 0.48 : 0.28))
                    .frame(height: 1)
                    .padding(.horizontal, AppMetrics.scaled(1))
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(AppPalette.ink.opacity(isEnabled ? 0.12 : 0.08))
                    .frame(height: 1)
                    .padding(.horizontal, AppMetrics.scaled(1))
            }
            .clipShape(RoundedRectangle(cornerRadius: AppMetrics.scaled(3)))
            .shadow(
                color: Color.black.opacity(isEnabled ? 0.12 : 0.08),
                radius: AppMetrics.scaled(1),
                y: AppMetrics.scaled(1)
            )
            .frame(minWidth: minimumWidth, minHeight: minimumHeight)
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}
