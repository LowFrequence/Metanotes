import Foundation

enum OutputSaveError: LocalizedError, Equatable {
    case outputNotVerified
    case blockingIssues
    case noFormatSelected
    case templateRequired
    case csvExportFailed(String)
    case roundTripFailed(String)
    case incomplete(String)
    case noSourceFolder
    case destinationNotFound(URL)
    case protectedInput(URL)
    case fileAlreadyExists(URL)
    case fileWriteFailed(URL, String)

    var errorDescription: String? {
        switch self {
        case .outputNotVerified:
            "The output must be verified before saving."
        case .blockingIssues:
            "Resolve blocking validation issues before saving."
        case .noFormatSelected:
            "Select at least one output format before saving."
        case .templateRequired:
            "Select and load the authoritative CSV template before saving."
        case .csvExportFailed(let message):
            message.isEmpty ? "CSV could not be written." : message
        case .roundTripFailed(let message):
            message.isEmpty ? "The saved output did not pass round-trip validation." : message
        case .incomplete(let message):
            message.isEmpty ? "Save incomplete. Some output files may remain in the destination." : message
        case .noSourceFolder:
            "The source folder is unavailable. Choose a destination before saving."
        case .destinationNotFound(let url):
            "The destination folder could not be found: \(url.path)"
        case .protectedInput(let url):
            "The output path is reserved for an input or the original template: \(url.lastPathComponent)"
        case .fileAlreadyExists(let url):
            "The output file already exists: \(url.lastPathComponent)"
        case .fileWriteFailed(let url, let message):
            "Could not save \(url.lastPathComponent): \(message)"
        }
    }
}

enum OutputSaveFailure: Equatable {
    case destinationUnavailable(String)
    case saveFailed(String)
    case incomplete(String)

    init(error: Error) {
        guard let saveError = error as? OutputSaveError else {
            self = .saveFailed(error.localizedDescription)
            return
        }

        switch saveError {
        case .noSourceFolder, .destinationNotFound:
            self = .destinationUnavailable(saveError.localizedDescription)
        case .incomplete:
            self = .incomplete(saveError.localizedDescription)
        default:
            self = .saveFailed(saveError.localizedDescription)
        }
    }

    var title: String {
        switch self {
        case .destinationUnavailable:
            "Destination unavailable"
        case .saveFailed:
            "Save failed"
        case .incomplete:
            "Save incomplete"
        }
    }

    var message: String {
        switch self {
        case .destinationUnavailable(let message), .saveFailed(let message), .incomplete(let message):
            message
        }
    }

    var allowsRetry: Bool {
        switch self {
        case .destinationUnavailable, .incomplete:
            false
        case .saveFailed:
            true
        }
    }
}

enum OutputSaveState: Equatable {
    case ready
    case saved
    case failed(OutputSaveFailure)

    var failure: OutputSaveFailure? {
        guard case .failed(let failure) = self else { return nil }
        return failure
    }

    var allowsSave: Bool {
        switch self {
        case .ready:
            true
        case .saved:
            true
        case .failed(let failure):
            failure.allowsRetry
        }
    }
}

enum OutputSaver {
    static func save(session: ImportSession) throws -> [URL] {
        let plan: ExportPlan

        do {
            plan = try ExportPlanBuilder.make(from: session)
        } catch ExportPlanError.outputNotVerified {
            throw OutputSaveError.outputNotVerified
        } catch ExportPlanError.blockingIssues {
            throw OutputSaveError.blockingIssues
        } catch ExportPlanError.noFormatSelected {
            throw OutputSaveError.noFormatSelected
        }

        guard let templateURL = session.templateURL,
              let templateStructure = session.templateStructure,
              let templateTitle = templateStructure.titleRow.first else {
            throw OutputSaveError.templateRequired
        }

        let outputURLs = try outputURLs(
            for: plan.destination,
            filenames: plan.filenames,
            sourceFiles: session.sourceFiles
        )
        let destination = outputURLs.first?.deletingLastPathComponent()
            ?? FileManager.default.temporaryDirectory
        let protectedURLs = Set(
            session.sourceFiles.map { canonicalURL($0.url) }
                + [canonicalURL(templateURL)]
        )

        for outputURL in outputURLs {
            if protectedURLs.contains(canonicalURL(outputURL)) {
                throw OutputSaveError.protectedInput(outputURL)
            }
            if FileManager.default.fileExists(atPath: outputURL.path) {
                throw OutputSaveError.fileAlreadyExists(outputURL)
            }
        }

        let csvURL = outputURLs.first { $0.pathExtension.lowercased() == "csv" }
        guard let csvURL else { throw OutputSaveError.noFormatSelected }

        var createdURLs: [URL] = []

        do {
            do {
                let data = try CSVOutputBuilder.makeData(
                    columns: session.outputColumns,
                    rows: session.generatedOutputRows,
                    title: templateTitle
                )
                try data.write(to: csvURL, options: .withoutOverwriting)
            } catch {
                throw OutputSaveError.csvExportFailed(error.localizedDescription)
            }
            createdURLs.append(csvURL)

            do {
                try OutputRoundTripValidator.validateCSV(
                    at: csvURL,
                    columns: session.outputColumns,
                    rows: session.generatedOutputRows,
                    title: templateTitle
                )
            } catch {
                throw OutputSaveError.roundTripFailed(error.localizedDescription)
            }
        } catch let error as OutputSaveError {
            let remainingURLs = removeCreatedOutputs(createdURLs + outputURLs)
            if !remainingURLs.isEmpty {
                let remainingNames = remainingURLs.map { $0.lastPathComponent }.joined(separator: ", ")
                throw OutputSaveError.incomplete(
                    "Some output files may remain in the destination: \(remainingNames)"
                )
            }
            throw error
        } catch {
            let remainingURLs = removeCreatedOutputs(createdURLs + outputURLs)
            if !remainingURLs.isEmpty {
                let remainingNames = remainingURLs.map { $0.lastPathComponent }.joined(separator: ", ")
                throw OutputSaveError.incomplete(
                    "Some output files may remain in the destination: \(remainingNames)"
                )
            }
            let failedURL = outputURLs.first(where: { !FileManager.default.fileExists(atPath: $0.path) })
                ?? outputURLs.last
                ?? destination
            throw OutputSaveError.fileWriteFailed(failedURL, error.localizedDescription)
        }

        return outputURLs.filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    private static func removeCreatedOutputs(_ urls: [URL]) -> [URL] {
        var remainingURLs: [URL] = []
        for url in urls {
            guard FileManager.default.fileExists(atPath: url.path) else { continue }
            do {
                try FileManager.default.removeItem(at: url)
            } catch {
                remainingURLs.append(url)
            }
        }
        return remainingURLs
    }

    private static func canonicalURL(_ url: URL) -> URL {
        url.resolvingSymlinksInPath().standardizedFileURL
    }

    private static func destinationFolder(
        for destination: DestinationMode,
        sourceFiles: [SourceFile]
    ) throws -> URL {
        let folder: URL

        switch destination {
        case .sourceFolder:
            guard let sourceURL = sourceFiles.first?.url else {
                throw OutputSaveError.noSourceFolder
            }
            folder = sourceURL.deletingLastPathComponent()
        case .customFolder(let url):
            folder = url
        case .customFile(let url):
            folder = url.deletingLastPathComponent()
        }

        var isDirectory = ObjCBool(false)
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw OutputSaveError.destinationNotFound(folder)
        }

        return folder
    }

    private static func outputURLs(
        for destination: DestinationMode,
        filenames: [String],
        sourceFiles: [SourceFile]
    ) throws -> [URL] {
        if case .customFile(let fileURL) = destination {
            let folder = try destinationFolder(for: destination, sourceFiles: sourceFiles)
            guard filenames.count > 1 else { return [fileURL] }

            let baseName = fileURL.deletingPathExtension().lastPathComponent
            return filenames.map { filename in
                let extensionName = URL(fileURLWithPath: filename).pathExtension
                return folder.appendingPathComponent("\(baseName).\(extensionName)")
            }
        }

        let folder = try destinationFolder(for: destination, sourceFiles: sourceFiles)
        return filenames.map(folder.appendingPathComponent)
    }
}
