import Foundation

struct SourceTable: Equatable {
    let sheet: SourceSheet
    let headers: [SourceHeader]
    let rows: [SourceRow]
}

enum SourceDataLoader {
    static func loadCSV(from file: SourceFile) throws -> SourceTable {
        let records = try RawCSVReader().readRecords(from: file.url)
        guard let headerNames = records.first else { throw CSVReadError.emptyFile }

        let sheet = SourceSheet(sourceFileID: file.id, name: file.displayName)
        let headers = headerNames.enumerated().map { index, name in
            SourceHeader(
                sourceFileID: file.id,
                sheetID: sheet.id,
                columnIndex: index,
                name: name
            )
        }
        let rows = records.dropFirst().enumerated().map { index, values in
            SourceRow(
                sourceFileID: file.id,
                sheetID: sheet.id,
                rowNumber: index + 2,
                values: values
            )
        }

        return SourceTable(sheet: sheet, headers: headers, rows: rows)
    }
}
