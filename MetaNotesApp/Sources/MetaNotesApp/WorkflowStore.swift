import Foundation
import AppKit
import UniformTypeIdentifiers

@MainActor
final class WorkflowStore: ObservableObject {
    private static let standardPresetName = "Standard Shot Log"
    private static let standardPresetID = UUID(uuidString: "A4D7A98E-7DCE-4F15-91CC-5D5B9C6F3F40")!

    @Published private(set) var currentStep: WorkflowStep = .addFiles
    @Published private(set) var session = ImportSession()
    @Published private(set) var lastImportError: String?
    @Published private(set) var lastTemplateError: String?
    @Published private(set) var isLoadingTemplate = false
    @Published private(set) var saveState: OutputSaveState = .ready
    @Published private(set) var savedOutputURLs: [URL] = []
    @Published private(set) var lastSaveError: String?

    private let preferences: AppPreferences
    private var templateLoadTask: Task<Void, Never>?

    init(preferences: AppPreferences = AppPreferences()) {
        self.preferences = preferences
        session.templateURL = Self.usableTemplateURL(preferences.templateURL)
    }

    var canContinue: Bool {
        switch currentStep {
        case .addFiles:
            !session.sourceFiles.isEmpty
                && !session.hasSourceBlockingIssues
                && session.sourceFiles.allSatisfy { $0.validationState == .passed }
        case .reviewFiles:
            !session.sourceFiles.isEmpty && !session.hasSourceBlockingIssues
        case .columnsAndMapping:
            !session.outputColumns.isEmpty
                && session.outputColumns.allSatisfy { column in
                    !column.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                }
        case .qAndAutoFill:
            QValueRule.isValid(session.qValue)
        case .generateAndVerify:
            session.verificationState == .passed
        case .saveAndExport:
            false
        }
    }

    var canGenerateAndVerify: Bool {
        currentStep == .generateAndVerify
            && !session.hasSourceBlockingIssues
            && session.hasCompleteMappings
            && session.validationConfiguration != nil
            && QValueRule.isValid(session.qValue)
            && session.verificationState != .blocked
    }

    var canSave: Bool {
        currentStep == .saveAndExport
            && session.verificationState == .passed
            && !session.hasBlockingIssues
            && !session.selectedFormats.isEmpty
            && session.templateURL != nil
            && saveState.allowsSave
    }

    var selectedSourceFile: SourceFile? {
        guard let selectedID = session.selectedSourceFileID else { return nil }
        return session.sourceFiles.first { $0.id == selectedID }
    }

    var hasSavedStandardShotLogPreset: Bool {
        hasSavedPreset(named: Self.standardPresetName)
    }

    struct PresetSummary: Identifiable, Equatable {
        let id: UUID
        let name: String
        let isBuiltIn: Bool
    }

    var standardPresetID: UUID {
        Self.standardPresetID
    }

    var availablePresets: [PresetSummary] {
        [PresetSummary(id: Self.standardPresetID, name: Self.standardPresetName, isBuiltIn: true)]
            + preferences.savedPresets.compactMap { preset in
                guard !preset.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
                return PresetSummary(id: preset.id, name: preset.name, isBuiltIn: false)
            }
    }

    var availablePresetNames: [String] {
        availablePresets.map(\.name)
    }

    func hasSavedPreset(named name: String) -> Bool {
        preferences.savedPresets.contains { $0.name == name }
            || (name == Self.standardPresetName && preferences.standardShotLogPreset != nil)
    }

    func presentFileImporter() {
        lastImportError = nil

        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.allowsMultipleSelection = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false

        guard panel.runModal() == .OK else { return }
        handleImportedFiles(.success(panel.urls))
    }

    func presentTemplateImporter() {
        guard !isLoadingTemplate else { return }
        lastTemplateError = nil

        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false
        panel.treatsFilePackagesAsDirectories = false

        // A single-selection panel exposes its canonical selection through `url`.
        // Keep the array fallback for compatibility with AppKit variants that only
        // populate `urls`.
        let response = panel.runModal()
        let selectedURL = panel.url ?? panel.urls.first

        guard response == .OK || selectedURL != nil else {
            lastTemplateError = "No CSV template was selected."
            return
        }
        handleImportedTemplate(.success(selectedURL.map { [$0] } ?? []))
    }

    func handleImportedFiles(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            addSourceFiles(urls)
        case .failure(let error):
            lastImportError = error.localizedDescription
        }
    }

    func handleImportedTemplate(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else {
                lastTemplateError = "No CSV template was selected."
                return
            }

            loadTemplateResult(from: url)
        case .failure(let error):
            lastTemplateError = error.localizedDescription
        }
    }

    func loadStoredTemplate() {
        guard let url = session.templateURL else {
            lastTemplateError = "No saved CSV template is available."
            return
        }

        loadTemplateResult(from: url)
    }

    func handleDrop(_ providers: [NSItemProvider]) {
        lastImportError = nil

        for provider in providers {
            provider.loadDataRepresentation(forTypeIdentifier: UTType.fileURL.identifier) { [weak self] data, error in
                guard let data, let url = URL(dataRepresentation: data, relativeTo: nil) else {
                    Task { @MainActor [weak self] in
                        self?.lastImportError = error?.localizedDescription ?? "The dropped item could not be read."
                    }
                    return
                }

                Task { @MainActor [weak self] in
                    self?.addSourceFiles([url])
                }
            }
        }
    }

    func selectSourceFile(_ file: SourceFile) {
        session.selectedSourceFileID = file.id
    }

    func setSourceStructure(sheets: [SourceSheet], headers: [SourceHeader]) {
        session.sourceSheets = sheets
        session.sourceHeaders = headers
        session.sourceRows = []
        session.validationConfiguration = nil
        session.validationIssues = []
        session.preparedSourceRows = []
        applyAutomaticHeaderMappings()
        session.verificationState = .notStarted
    }

    func validateSourceRows(using configuration: SourceValidationConfiguration) {
        session.validationConfiguration = configuration
        applyAutomaticHeaderMappings()

        let result = SourceValidationEngine.validate(
            tables: session.sourceTables,
            configuration: configuration
        )
        session.validationIssues = result.issues
        session.outputVerificationIssues = []
        session.preparedSourceRows = result.preparedRows

        for index in session.sourceFiles.indices {
            guard let state = result.fileStates[session.sourceFiles[index].id] else { continue }
            session.sourceFiles[index].validationState = state
        }
        session.verificationState = result.issues.contains { $0.severity == .blocking } ? .blocked : .notStarted
    }

    func setTemplateColumns(_ columns: [TemplateColumn]) {
        session.templateColumns = columns
        session.outputVerificationIssues = []
        session.outputColumns = columns.map {
            OutputColumn(
                id: $0.id,
                name: $0.name,
                isRequired: $0.isRequired,
                kind: $0.kind,
                systemField: $0.systemField
            )
        }
        applyAutomaticHeaderMappings()
    }

    func setTemplateStructure(_ structure: TemplateStructure) throws {
        let columns = try ShotLogTemplateColumns.make(from: structure)
        session.templateStructure = structure
        setTemplateColumns(columns)
    }

    func loadTemplate(from url: URL) throws {
        let structure = try CSVTemplateReader.readValidated(from: url)
        try setTemplateStructure(structure)
        session.templateURL = url
        preferences.templateURL = url
    }

    func generateOutputRows() throws -> [GeneratedOutputRow] {
        guard let configuration = session.validationConfiguration else {
            throw OutputGenerationError.missingValidationConfiguration
        }

        let rows = try OutputRowGenerator.generate(
            tables: session.sourceTables,
            rows: session.preparedSourceRows,
            outputColumns: session.outputColumns,
            validationConfiguration: configuration,
            qValue: session.qValue
        )
        session.generatedOutputRows = rows
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
        return rows
    }

    @discardableResult
    func verifyGeneratedOutput(_ rows: [GeneratedOutputRow]? = nil) -> OutputVerificationResult {
        let generatedRows = rows ?? session.generatedOutputRows
        session.generatedOutputRows = generatedRows

        let result = OutputVerificationEngine.verify(
            expectedRows: session.preparedSourceRows,
            generatedRows: generatedRows,
            outputColumns: session.outputColumns
        )
        session.outputVerificationIssues = result.issues
        session.verificationState = result.passed && !session.hasBlockingIssues ? .passed : .blocked
        return result
    }

    func makeExportPlan() throws -> ExportPlan {
        try ExportPlanBuilder.make(from: session)
    }

    func saveOutput() {
        guard canSave else { return }

        do {
            savedOutputURLs = try OutputSaver.save(session: session)
            lastSaveError = nil
            saveState = .saved
        } catch {
            savedOutputURLs = []
            let failure = outputSaveFailure(for: error)
            lastSaveError = failure.message
            saveState = .failed(failure)
        }
    }

    func resetWorkflow() {
        templateLoadTask?.cancel()
        templateLoadTask = nil

        session = ImportSession()
        session.templateURL = Self.usableTemplateURL(preferences.templateURL)
        currentStep = .addFiles
        lastImportError = nil
        lastTemplateError = nil
        isLoadingTemplate = false
        saveState = .ready
        savedOutputURLs = []
        lastSaveError = nil
    }

    func generateAndVerify() {
        guard canGenerateAndVerify else { return }

        do {
            let rows = try generateOutputRows()
            verifyGeneratedOutput(rows)
        } catch {
            session.outputVerificationIssues = [
                ValidationIssue(
                    severity: .blocking,
                    message: error.localizedDescription
                )
            ]
            session.verificationState = .blocked
        }
    }

    func addOutputColumn(named name: String = "New Column") {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        session.outputColumns.append(
            OutputColumn(
                id: "added-\(UUID().uuidString)",
                name: trimmedName,
                kind: .added
            )
        )
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
        applyAutomaticHeaderMappings()
    }

    func renameOutputColumn(id: String, to name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let index = session.outputColumns.firstIndex(where: { $0.id == id }) else { return }

        session.outputColumns[index].name = trimmedName
        session.outputVerificationIssues = []
        session.verificationState = .notStarted

        // TextField sends an empty value while the user replaces a name.
        // Keep that temporary editing state; the mapping gate prevents an
        // unfinished column from continuing until the user enters a name.
        if !trimmedName.isEmpty {
            applyAutomaticHeaderMappings()
        }
    }

    func setOutputColumnSource(id: String, sourceHeaderName: String?) {
        guard let index = session.outputColumns.firstIndex(where: { $0.id == id }) else { return }
        guard session.outputColumns[index].kind != .systemGenerated else { return }

        if let sourceHeaderName,
           !session.sourceHeaders.contains(where: { $0.name == sourceHeaderName }) {
            return
        }

        session.outputColumns[index].sourceHeaderID = sourceHeaderName
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
    }

    func saveStandardShotLogPreset() {
        // Kept for compatibility with older callers. New UI must not call this
        // because the built-in Standard Shot Log is immutable.
        guard !session.outputColumns.isEmpty else { return }
        preferences.standardShotLogPreset = SavedPreset(name: Self.standardPresetName, columns: session.outputColumns)
    }

    func loadStandardShotLogPreset() {
        loadPreset(named: Self.standardPresetName)
    }

    func savePreset(named name: String) {
        _ = savePresetAsNew(named: name)
    }

    @discardableResult
    func savePresetAsNew(named name: String) -> SavedPreset? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty,
              !session.outputColumns.isEmpty,
              !isReservedPresetName(trimmedName),
              preferences.savedPresets.allSatisfy({ $0.name != trimmedName }) else {
            return nil
        }

        let preset = SavedPreset(name: trimmedName, columns: session.outputColumns)
        preferences.savedPresets.append(preset)
        return preset
    }

    @discardableResult
    func updatePreset(id: UUID) -> Bool {
        guard id != Self.standardPresetID,
              let index = preferences.savedPresets.firstIndex(where: { $0.id == id }),
              !session.outputColumns.isEmpty else {
            return false
        }

        let existingPreset = preferences.savedPresets[index]
        preferences.savedPresets[index] = SavedPreset(
            id: existingPreset.id,
            name: existingPreset.name,
            columns: session.outputColumns
        )
        return true
    }

    @discardableResult
    func deletePreset(id: UUID) -> Bool {
        guard id != Self.standardPresetID,
              preferences.savedPresets.contains(where: { $0.id == id }) else {
            return false
        }

        preferences.savedPresets.removeAll { $0.id == id }
        return true
    }

    func preset(named name: String) -> SavedPreset? {
        preferences.savedPresets.first { $0.name == name }
    }

    private func isReservedPresetName(_ name: String) -> Bool {
        name == Self.standardPresetName
    }

    func loadPreset(named name: String) {
        let preset = preferences.savedPresets.first(where: { $0.name == name })
            ?? (name == Self.standardPresetName ? preferences.standardShotLogPreset : nil)

        guard let preset else {
            applyAutomaticHeaderMappings()
            return
        }

        let availableSourceHeaderNames = Set(session.sourceHeaders.map(\.name))
        session.outputColumns = preset.columns.map {
            $0.outputColumn(availableSourceHeaderNames: availableSourceHeaderNames)
        }
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
    }

    func loadPreset(id: UUID) {
        if id == Self.standardPresetID {
            loadStandardShotLogPreset()
            return
        }

        guard let preset = preferences.savedPresets.first(where: { $0.id == id }) else { return }
        loadPreset(named: preset.name)
    }

    func removeOutputColumn(id: String) {
        guard let column = session.outputColumns.first(where: { $0.id == id }), column.isRemovable else { return }
        session.outputColumns.removeAll { $0.id == id }
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
    }

    func moveOutputColumn(from source: IndexSet, to destination: Int) {
        session.outputColumns.move(fromOffsets: source, toOffset: destination)
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
    }

    func applyAutomaticHeaderMappings() {
        session.outputColumns = SourceHeaderMapper.apply(
            to: session.outputColumns,
            sourceHeaders: session.sourceHeaders,
            sourceTables: session.sourceTables,
            clipNameHeaderName: session.validationConfiguration?.clipNameHeaderName
        )
    }

    func removeSourceFile(_ file: SourceFile) {
        session.sourceFiles.removeAll { $0.id == file.id }

        if session.selectedSourceFileID == file.id {
            session.selectedSourceFileID = session.sourceFiles.first?.id
        }

        session.validationIssues.removeAll { $0.sourceFileID == file.id }
        session.sourceSheets.removeAll { $0.sourceFileID == file.id }
        session.sourceHeaders.removeAll { $0.sourceFileID == file.id }
        session.sourceRows.removeAll { $0.sourceFileID == file.id }
        session.preparedSourceRows.removeAll { $0.sourceFileID == file.id }
        resetDownstreamState()
    }

    func setQValue(_ value: String) {
        session.qValue = value
        session.outputVerificationIssues = []
        session.verificationState = .notStarted
    }

    func toggleFormat(_ format: OutputFormat) {
        if session.selectedFormats.contains(format) {
            session.selectedFormats.remove(format)
        } else {
            session.selectedFormats.insert(format)
        }
        resetSaveState()
    }

    @discardableResult
    func chooseDestination() -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.nameFieldStringValue = "\(session.outputBaseName).csv"
        panel.directoryURL = defaultDestinationDirectory()

        guard panel.runModal() == .OK, let url = panel.url else { return false }
        session.destination = .customFile(url)
        resetSaveState()
        return true
    }

    private func defaultDestinationDirectory() -> URL? {
        switch session.destination {
        case .sourceFolder:
            return session.sourceFiles.first?.url.deletingLastPathComponent()
        case .customFolder(let url):
            return url
        case .customFile(let url):
            return url.deletingLastPathComponent()
        }
    }

    func advance() {
        guard canContinue else { return }

        switch currentStep {
        case .addFiles:
            loadTemplateIfNeeded()
            currentStep = .columnsAndMapping
        case .reviewFiles:
            currentStep = .columnsAndMapping
        case .columnsAndMapping:
            session.qValue = session.qValue ?? "00"
            currentStep = .qAndAutoFill
        case .qAndAutoFill:
            session.qValue = QValueRule.outputValue(for: session.qValue)
            currentStep = .generateAndVerify
        case .generateAndVerify:
            resetSaveState()
            currentStep = .saveAndExport
        case .saveAndExport:
            break
        }
    }

    func goBack() {
        switch currentStep {
        case .addFiles:
            break
        case .reviewFiles:
            currentStep = .addFiles
        case .columnsAndMapping:
            currentStep = .addFiles
        case .qAndAutoFill:
            currentStep = .columnsAndMapping
        case .generateAndVerify:
            session.outputVerificationIssues = []
            session.verificationState = .notStarted
            currentStep = .qAndAutoFill
        case .saveAndExport:
            resetSaveState()
            currentStep = .generateAndVerify
        }
    }

    private func addSourceFiles(_ urls: [URL]) {
        let supportedURLs = urls.filter(isSupportedSourceURL)
        let unsupportedNames = urls
            .filter { !isSupportedSourceURL($0) }
            .map(\.lastPathComponent)
        let existingIDs = Set(session.sourceFiles.map(\.id))
        let duplicateNames = supportedURLs
            .filter { existingIDs.contains(SourceFile(url: $0).id) }
            .map(\.lastPathComponent)
        let newFiles = supportedURLs
            .filter { !existingIDs.contains(SourceFile(url: $0).id) }
            .map { SourceFile(url: $0) }

        guard !newFiles.isEmpty else {
            lastImportError = importMessage(unsupportedNames: unsupportedNames, duplicateNames: duplicateNames)
            return
        }

        session.sourceFiles.append(contentsOf: newFiles)
        session.selectedSourceFileID = session.selectedSourceFileID ?? newFiles.first?.id
        resetDownstreamState()

        let structureMessages = newFiles.compactMap(loadCSVStructure)
        if structureMessages.isEmpty {
            validateSourceRowsAutomaticallyIfReady()
        }
        let importMessages = importMessage(unsupportedNames: unsupportedNames, duplicateNames: duplicateNames)
        lastImportError = [importMessages, structureMessages.isEmpty ? nil : structureMessages.joined(separator: "  ")]
            .compactMap { $0 }
            .joined(separator: "  ")
        if lastImportError?.isEmpty == true {
            lastImportError = nil
        }
    }

    private func loadTemplateResult(from url: URL) {
        templateLoadTask?.cancel()
        lastTemplateError = nil
        isLoadingTemplate = true

        templateLoadTask = Task { @MainActor [weak self] in
            do {
                let structure = try await Task.detached(priority: .userInitiated) {
                    try CSVTemplateReader.readValidated(from: url)
                }.value

                guard !Task.isCancelled, let self else { return }

                try self.setTemplateStructure(structure)
                self.session.templateURL = url
                self.preferences.templateURL = url
                self.lastTemplateError = nil
            } catch {
                guard !Task.isCancelled, let self else { return }
                self.lastTemplateError = error.localizedDescription
            }

            self?.isLoadingTemplate = false
        }
    }

    private func loadTemplateIfNeeded() {
        guard session.templateStructure == nil, !isLoadingTemplate else { return }
        guard let templateURL = session.templateURL ?? Self.bundledDefaultTemplateURL() else {
            lastTemplateError = "The default CSV Shot Log template is unavailable."
            return
        }

        session.templateURL = templateURL
        preferences.templateURL = templateURL
        loadTemplateResult(from: templateURL)
    }

    private static func bundledDefaultTemplateURL() -> URL? {
        Bundle.main.url(forResource: "Shot Log Template", withExtension: "csv")
    }

    private static func usableTemplateURL(_ preferredURL: URL?) -> URL? {
        guard let preferredURL,
              preferredURL.pathExtension.lowercased() == "csv",
              FileManager.default.fileExists(atPath: preferredURL.path) else {
            return bundledDefaultTemplateURL()
        }
        return preferredURL
    }

    private func resetDownstreamState() {
        session.verificationState = .notStarted
        session.validationConfiguration = nil
        session.validationIssues = []
        session.outputVerificationIssues = []
        session.preparedSourceRows = []
        session.generatedOutputRows = []
        session.sourceFiles = session.sourceFiles.map { file in
            var resetFile = file
            resetFile.validationState = .pending
            return resetFile
        }
        resetSaveState()
    }

    private func validateSourceRowsAutomaticallyIfReady() {
        let sourceFileIDs = Set(session.sourceFiles.map(\.id))
        let structuredFileIDs = Set(session.sourceSheets.map(\.sourceFileID))

        guard !sourceFileIDs.isEmpty,
              sourceFileIDs.isSubset(of: structuredFileIDs),
              !session.sourceRows.isEmpty else {
            return
        }

        do {
            let configuration = try SourceValidationConfigurationDetector.detect(
                tables: session.sourceTables
            )
            validateSourceRows(using: configuration)
        } catch {
            session.validationConfiguration = nil
            session.validationIssues = [
                ValidationIssue(
                    severity: .blocking,
                    message: error.localizedDescription
                )
            ]
            session.outputVerificationIssues = []
            session.preparedSourceRows = []
            session.sourceFiles = session.sourceFiles.map { file in
                var blockedFile = file
                blockedFile.validationState = .blocked
                return blockedFile
            }
            session.verificationState = .notStarted
        }
    }

    private func resetSaveState() {
        saveState = .ready
        savedOutputURLs = []
        lastSaveError = nil
    }

    private func outputSaveFailure(for error: Error) -> OutputSaveFailure {
        OutputSaveFailure(error: error)
    }

    private func loadCSVStructure(_ file: SourceFile) -> String? {
        guard file.url.pathExtension.lowercased() == "csv" else { return nil }

        do {
            let table = try SourceDataLoader.loadCSV(from: file)
            session.sourceSheets.removeAll { $0.sourceFileID == file.id }
            session.sourceHeaders.removeAll { $0.sourceFileID == file.id }
            session.sourceRows.removeAll { $0.sourceFileID == file.id }
            session.preparedSourceRows.removeAll { $0.sourceFileID == file.id }
            session.sourceSheets.append(table.sheet)
            session.sourceHeaders.append(contentsOf: table.headers)
            session.sourceRows.append(contentsOf: table.rows)
            applyAutomaticHeaderMappings()
            return nil
        } catch {
            let issue = ValidationIssue(
                severity: .blocking,
                message: "\(file.displayName): \(error.localizedDescription)",
                sourceFileID: file.id
            )
            session.validationIssues.append(issue)
            session.verificationState = .blocked
            session.sourceFiles = session.sourceFiles.map { sourceFile in
                guard sourceFile.id == file.id else { return sourceFile }
                var blockedFile = sourceFile
                blockedFile.validationState = .blocked
                return blockedFile
            }
            return issue.message
        }
    }

    private func isSupportedSourceURL(_ url: URL) -> Bool {
        var isDirectory = ObjCBool(false)
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else {
            return false
        }

        return url.pathExtension.lowercased() == "csv"
    }

    private func importMessage(unsupportedNames: [String], duplicateNames: [String]) -> String? {
        var messages: [String] = []

        if !unsupportedNames.isEmpty {
            messages.append("Ignored unsupported items: \(unsupportedNames.joined(separator: ", "))")
        }

        if !duplicateNames.isEmpty {
            messages.append("Already added: \(duplicateNames.joined(separator: ", "))")
        }

        return messages.isEmpty ? nil : messages.joined(separator: "  ")
    }

}
