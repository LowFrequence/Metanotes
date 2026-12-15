import Foundation

enum OutputRoundTripError: LocalizedError, Equatable {
    case missingTitleRow(OutputFormat)
    case titleMismatch(OutputFormat, expected: String, actual: String)
    case headerMismatch(OutputFormat)
    case rowCountMismatch(OutputFormat, expected: Int, actual: Int)
    case columnCountMismatch(OutputFormat, row: Int, expected: Int, actual: Int)
    case cellMismatch(OutputFormat, row: Int, column: Int, expected: String, actual: String)

    var errorDescription: String? {
        switch self {
        case .missingTitleRow(let format):
            "\(format.rawValue) output is missing the title row."
        case .titleMismatch(let format, let expected, let actual):
            "\(format.rawValue) title mismatch. Expected \(expected), got \(actual)."
        case .headerMismatch(let format):
            "\(format.rawValue) output headers do not match the verified template headers."
        case .rowCountMismatch(let format, let expected, let actual):
            "\(format.rawValue) row count mismatch. Expected \(expected), got \(actual)."
        case .columnCountMismatch(let format, let row, let expected, let actual):
            "\(format.rawValue) row \(row) has \(actual) columns; expected \(expected)."
        case .cellMismatch(let format, let row, let column, let expected, let actual):
            "\(format.rawValue) cell mismatch at row \(row), column \(column). Expected \(expected), got \(actual)."
        }
    }
}

enum OutputRoundTripValidator {
    static func validateCSV(
        at url: URL,
        columns: [OutputColumn],
        rows: [GeneratedOutputRow],
        title: String = ShotLogTemplateColumns.expectedTitle
    ) throws {
        let records = try RawCSVReader().readRecords(from: url)
        guard let titleRow = records.first else {
            throw OutputRoundTripError.missingTitleRow(.csv)
        }

        let headerNames = records.dropFirst().first ?? []
        let dataRows = records.dropFirst(2)

        try validate(
            format: .csv,
            titleRow: titleRow,
            headerNames: headerNames,
            dataRows: Array(dataRows),
            columns: columns,
            rows: rows,
            title: title
        )
    }

    private static func validate(
        format: OutputFormat,
        titleRow: [String],
        headerNames: [String],
        dataRows: [[String]],
        columns: [OutputColumn],
        rows: [GeneratedOutputRow],
        title: String
    ) throws {
        guard let actualTitle = titleRow.first else {
            throw OutputRoundTripError.missingTitleRow(format)
        }
        guard actualTitle == title else {
            throw OutputRoundTripError.titleMismatch(
                format,
                expected: title,
                actual: actualTitle
            )
        }

        let expectedHeaders = columns.map(\.name)
        guard headerNames == expectedHeaders else {
            throw OutputRoundTripError.headerMismatch(format)
        }
        guard dataRows.count == rows.count else {
            throw OutputRoundTripError.rowCountMismatch(
                format,
                expected: rows.count,
                actual: dataRows.count
            )
        }

        for (rowIndex, expectedRow) in rows.enumerated() {
            let actualRow = dataRows[rowIndex]
            guard actualRow.count == expectedHeaders.count else {
                throw OutputRoundTripError.columnCountMismatch(
                    format,
                    row: rowIndex + 1,
                    expected: expectedHeaders.count,
                    actual: actualRow.count
                )
            }

            for (columnIndex, expectedValue) in expectedRow.values.enumerated() {
                let actualValue = actualRow[columnIndex]
                guard actualValue == expectedValue else {
                    throw OutputRoundTripError.cellMismatch(
                        format,
                        row: rowIndex + 1,
                        column: columnIndex + 1,
                        expected: expectedValue,
                        actual: actualValue
                    )
                }
            }
        }
    }
}
