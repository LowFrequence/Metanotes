import Foundation

enum SourceValidationConfigurationDetectionError: LocalizedError, Equatable {
    case noSourceTables
    case noClipNameOrFileNameColumn

    var errorDescription: String? {
        switch self {
        case .noSourceTables:
            "No source metadata tables are ready for validation."
        case .noClipNameOrFileNameColumn:
            "MetaNotes could not auto-detect a clip name or file name column."
        }
    }
}

enum SourceValidationConfigurationDetector {
    static func detect(tables: [SourceTable]) throws -> SourceValidationConfiguration {
        guard let firstTable = tables.first, !tables.isEmpty else {
            throw SourceValidationConfigurationDetectionError.noSourceTables
        }

        let commonHeaderNames = firstTable.headers
            .map(\.name)
            .filter { name in
                !name.isEmpty && tables.dropFirst().allSatisfy { table in
                    table.headers.contains { $0.name == name }
                }
            }

        let candidates = commonHeaderNames.map { name in
            (name: name, parseableValues: parseableValueCount(named: name, in: tables))
        }

        guard let clipNameHeader = candidates
            .filter({ $0.parseableValues > 0 })
            .max(by: isLowerPriority) else {
            throw SourceValidationConfigurationDetectionError.noClipNameOrFileNameColumn
        }

        return SourceValidationConfiguration(
            clipNameHeaderName: clipNameHeader.name,
            comparedHeaderNames: commonHeaderNames.filter { $0 != clipNameHeader.name }
        )
    }

    private static func parseableValueCount(named name: String, in tables: [SourceTable]) -> Int {
        tables.reduce(0) { count, table in
            guard let header = table.headers.first(where: { $0.name == name }) else { return count }

            return count + table.rows.reduce(0) { rowCount, row in
                guard row.values.indices.contains(header.columnIndex),
                      ClipNameParser.parse(row.values[header.columnIndex]) != nil else {
                    return rowCount
                }
                return rowCount + 1
            }
        }
    }

    private static func isLowerPriority(
        _ left: (name: String, parseableValues: Int),
        _ right: (name: String, parseableValues: Int)
    ) -> Bool {
        if left.parseableValues != right.parseableValues {
            return left.parseableValues < right.parseableValues
        }

        return preferredHeaderPriority(left.name) > preferredHeaderPriority(right.name)
    }

    private static func preferredHeaderPriority(_ name: String) -> Int {
        switch name {
        case "Clip Name or Filename": return 0
        case "Clip Name": return 1
        case "File Name": return 2
        case "Filename": return 3
        case "Name": return 4
        default: return 5
        }
    }
}
