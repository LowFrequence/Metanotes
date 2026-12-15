import Foundation

enum CSVOutputError: LocalizedError, Equatable {
    case noColumns
    case emptyHeader(Int)
    case rowColumnCountMismatch(expected: Int, actual: Int)

    var errorDescription: String? {
        switch self {
        case .noColumns:
            "The output has no columns."
        case .emptyHeader(let index):
            "The output contains an empty header at column \(index + 1)."
        case .rowColumnCountMismatch(let expected, let actual):
            "The output row has \(actual) values; expected \(expected)."
        }
    }
}

enum CSVOutputBuilder {
    static let title = ShotLogTemplateColumns.expectedTitle

    static func makeData(
        columns: [OutputColumn],
        rows: [GeneratedOutputRow],
        title: String = ShotLogTemplateColumns.expectedTitle
    ) throws -> Data {
        guard !columns.isEmpty else {
            throw CSVOutputError.noColumns
        }

        for (index, column) in columns.enumerated() where column.name.isEmpty {
            throw CSVOutputError.emptyHeader(index)
        }

        let headerNames = columns.map(\.name)
        let titleRow = [title] + Array(repeating: "", count: max(0, headerNames.count - 1))
        var lines = [encodeRow(titleRow), encodeRow(headerNames)]

        for row in rows {
            guard row.values.count == headerNames.count else {
                throw CSVOutputError.rowColumnCountMismatch(
                    expected: headerNames.count,
                    actual: row.values.count
                )
            }
            lines.append(encodeRow(row.values))
        }

        return Data((lines.joined(separator: "\n") + "\n").utf8)
    }

    private static func encodeRow(_ values: [String]) -> String {
        values.map(encodeField).joined(separator: ",")
    }

    private static func encodeField(_ value: String) -> String {
        guard value.contains(",") || value.contains("\n") || value.contains("\r") || value.contains("\"") else {
            return value
        }
        return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}
