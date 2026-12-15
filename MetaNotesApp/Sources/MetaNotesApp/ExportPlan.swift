import Foundation

struct ExportPlan: Equatable {
    let baseName: String
    let formats: [OutputFormat]
    let destination: DestinationMode

    var filenames: [String] {
        formats.map { $0.filename(baseName: baseName) }
    }
}

enum ExportPlanError: LocalizedError, Equatable {
    case outputNotVerified
    case blockingIssues
    case noFormatSelected

    var errorDescription: String? {
        switch self {
        case .outputNotVerified:
            "The output must be verified before saving."
        case .blockingIssues:
            "Resolve blocking validation issues before saving."
        case .noFormatSelected:
            "Select at least one output format before saving."
        }
    }
}

enum ExportPlanBuilder {
    static func make(from session: ImportSession) throws -> ExportPlan {
        guard session.verificationState == .passed else {
            throw ExportPlanError.outputNotVerified
        }
        guard !session.hasBlockingIssues else {
            throw ExportPlanError.blockingIssues
        }
        guard !session.selectedFormats.isEmpty else {
            throw ExportPlanError.noFormatSelected
        }

        return ExportPlan(
            baseName: session.outputBaseName,
            formats: OutputFormat.allCases.filter { session.selectedFormats.contains($0) },
            destination: session.destination
        )
    }
}
