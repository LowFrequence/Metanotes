import Foundation

enum CSVTemplateReaderError: LocalizedError, Equatable {
    case invalidFile
    case missingTitleRow
    case missingHeaderRow

    var errorDescription: String? {
        switch self {
        case .invalidFile:
            "The selected CSV template could not be read as a file."
        case .missingTitleRow:
            "The CSV template title row is missing."
        case .missingHeaderRow:
            "The CSV template header row is missing."
        }
    }
}

enum CSVTemplateReader {
    static func readValidated(from url: URL) throws -> TemplateStructure {
        var isDirectory = ObjCBool(false)
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else {
            throw CSVTemplateReaderError.invalidFile
        }

        let records = try RawCSVReader().readRecords(from: url)
        guard let titleRow = records.first else {
            throw CSVTemplateReaderError.missingTitleRow
        }
        guard let headerNames = records.dropFirst().first else {
            throw CSVTemplateReaderError.missingHeaderRow
        }

        let structure = TemplateStructure(titleRow: titleRow, headerNames: headerNames)
        _ = try ShotLogTemplateColumns.make(from: structure)
        return structure
    }
}
