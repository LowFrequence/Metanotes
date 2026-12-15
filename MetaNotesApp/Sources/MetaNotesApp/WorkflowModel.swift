import Foundation

enum WorkflowStep: String, CaseIterable, Identifiable {
    case addFiles
    case reviewFiles
    case columnsAndMapping
    case qAndAutoFill
    case generateAndVerify
    case saveAndExport

    var id: String { rawValue }

    var title: String {
        switch self {
        case .addFiles: "Add Files"
        case .reviewFiles: "Review Files"
        case .columnsAndMapping: "Columns & Mapping"
        case .qAndAutoFill: "Q & Auto-fill"
        case .generateAndVerify: "Generate & Verify"
        case .saveAndExport: "Save / Export"
        }
    }
}

enum OutputFormat: String, CaseIterable, Identifiable, Hashable {
    case csv = "CSV"

    var id: String { rawValue }

    func filename(baseName: String) -> String {
        "\(baseName).\(rawValue.lowercased())"
    }
}

enum DestinationMode: Equatable {
    case sourceFolder
    case customFolder(URL)
    case customFile(URL)
}

enum FileValidationState: String, Equatable {
    case pending
    case checking
    case passed
    case blocked
}

struct SourceFile: Identifiable, Equatable {
    let url: URL
    var validationState: FileValidationState = .pending

    var id: String { url.resolvingSymlinksInPath().standardizedFileURL.path }
    var displayName: String { url.lastPathComponent }
    var fileTypeLabel: String { url.pathExtension.uppercased() }
}

struct SourceSheet: Identifiable, Equatable {
    let sourceFileID: String
    let name: String

    var id: String { "\(sourceFileID)::\(name)" }
}

struct SourceHeader: Identifiable, Equatable {
    let sourceFileID: String
    let sheetID: String
    let columnIndex: Int
    let name: String

    var id: String { "\(sourceFileID)::\(sheetID)::\(columnIndex)" }
}

struct SourceRow: Identifiable, Equatable {
    let sourceFileID: String
    let sheetID: String
    let rowNumber: Int
    let values: [String]

    var id: String { "\(sourceFileID)::\(sheetID)::\(rowNumber)" }
}

enum IssueSeverity: String, Equatable {
    case blocking
    case warning
}

struct ValidationIssue: Identifiable, Equatable {
    let id: UUID
    let severity: IssueSeverity
    let message: String
    let sourceFileID: String?
    let sourceSheetID: String?
    let rowIDs: [String]
    let counterpartSourceFileIDs: [String]

    init(
        id: UUID = UUID(),
        severity: IssueSeverity,
        message: String,
        sourceFileID: String? = nil,
        sourceSheetID: String? = nil,
        rowIDs: [String] = [],
        counterpartSourceFileIDs: [String] = []
    ) {
        self.id = id
        self.severity = severity
        self.message = message
        self.sourceFileID = sourceFileID
        self.sourceSheetID = sourceSheetID
        self.rowIDs = rowIDs
        self.counterpartSourceFileIDs = counterpartSourceFileIDs
    }
}

struct SourceValidationConfiguration: Equatable {
    let clipNameHeaderName: String
    let comparedHeaderNames: [String]
}

enum OutputColumnKind: String, Equatable, Codable {
    case template
    case added
    case systemGenerated
}

enum SystemGeneratedField: String, Equatable, Codable {
    case cameraName
    case cameraAngle
    case q
}

struct TemplateColumn: Identifiable, Equatable {
    let id: String
    let name: String
    let isRequired: Bool
    let kind: OutputColumnKind
    let systemField: SystemGeneratedField?

    init(
        id: String,
        name: String,
        isRequired: Bool,
        kind: OutputColumnKind,
        systemField: SystemGeneratedField? = nil
    ) {
        self.id = id
        self.name = name
        self.isRequired = isRequired
        self.kind = kind
        self.systemField = systemField
    }
}

struct OutputColumn: Identifiable, Equatable {
    let id: String
    var name: String
    var sourceHeaderID: String?
    let isRequired: Bool
    let kind: OutputColumnKind
    let systemField: SystemGeneratedField?

    init(
        id: String,
        name: String,
        sourceHeaderID: String? = nil,
        isRequired: Bool = false,
        kind: OutputColumnKind,
        systemField: SystemGeneratedField? = nil
    ) {
        self.id = id
        self.name = name
        self.sourceHeaderID = sourceHeaderID
        self.isRequired = isRequired
        self.kind = kind
        self.systemField = systemField
    }

    var isMapped: Bool {
        kind == .systemGenerated || sourceHeaderID != nil
    }

    var isRemovable: Bool {
        !isRequired && kind != .systemGenerated
    }
}

enum VerificationState: Equatable {
    case notStarted
    case blocked
    case passed
}

struct ImportSession: Equatable {
    var sourceFiles: [SourceFile] = []
    var selectedSourceFileID: String?
    var sourceSheets: [SourceSheet] = []
    var sourceHeaders: [SourceHeader] = []
    var sourceRows: [SourceRow] = []
    var validationConfiguration: SourceValidationConfiguration?
    var preparedSourceRows: [SourceRow] = []
    var templateURL: URL?
    var templateStructure: TemplateStructure?
    var templateColumns: [TemplateColumn] = []
    var outputColumns: [OutputColumn] = []
    var generatedOutputRows: [GeneratedOutputRow] = []
    var qValue: String?
    var validationIssues: [ValidationIssue] = []
    var outputVerificationIssues: [ValidationIssue] = []
    var verificationState: VerificationState = .notStarted
    var selectedFormats: Set<OutputFormat> = [.csv]
    var destination: DestinationMode = .sourceFolder

    var hasBlockingIssues: Bool {
        hasSourceBlockingIssues || outputVerificationIssues.contains { $0.severity == .blocking }
    }

    var hasSourceBlockingIssues: Bool {
        validationIssues.contains { $0.severity == .blocking }
    }

    var hasCompleteMappings: Bool {
        !outputColumns.isEmpty && outputColumns.allSatisfy { column in
            !column.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && (column.kind != .added || column.isMapped)
        }
    }

    var outputBaseName: String {
        let trimmedQ = qValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedQ.isEmpty ? "Shot Log" : "Shot Log Q\(trimmedQ)"
    }

    var sourceTables: [SourceTable] {
        sourceSheets.map { sheet in
            SourceTable(
                sheet: sheet,
                headers: sourceHeaders.filter { $0.sheetID == sheet.id },
                rows: sourceRows.filter { $0.sheetID == sheet.id }
            )
        }
    }
}
