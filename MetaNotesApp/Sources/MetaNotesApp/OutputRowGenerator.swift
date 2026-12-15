import Foundation

struct GeneratedOutputRow: Equatable {
    let sourceRowID: String
    let values: [String]
}

enum OutputGenerationError: LocalizedError, Equatable {
    case unmappedColumn(String)
    case missingSystemField(String)
    case invalidQValue
    case missingValidationConfiguration

    var errorDescription: String? {
        switch self {
        case .unmappedColumn(let name):
            "Output column is not mapped: \(name)"
        case .missingSystemField(let name):
            "System-generated field is not configured: \(name)"
        case .invalidQValue:
            "Q value is invalid."
        case .missingValidationConfiguration:
            "Validation configuration is not available."
        }
    }
}

enum OutputRowGenerator {
    static func generate(
        tables: [SourceTable],
        rows: [SourceRow],
        outputColumns: [OutputColumn],
        validationConfiguration: SourceValidationConfiguration,
        qValue: String?
    ) throws -> [GeneratedOutputRow] {
        guard QValueRule.isValid(qValue) else {
            throw OutputGenerationError.invalidQValue
        }

        let tableBySheetID = Dictionary(uniqueKeysWithValues: tables.map { ($0.sheet.id, $0) })
        let outputQValue = QValueRule.outputValue(for: qValue) ?? ""

        return try rows.map { row in
            let table = tableBySheetID[row.sheetID]
            let clipName = sourceValue(
                named: validationConfiguration.clipNameHeaderName,
                in: row,
                table: table
            )
            let cameraValues = CameraAutoFillRule.values(for: clipName)

            let values = try outputColumns.map { column in
                try value(
                    for: column,
                    row: row,
                    table: table,
                    cameraValues: cameraValues,
                    qValue: outputQValue
                )
            }

            return GeneratedOutputRow(sourceRowID: row.id, values: values)
        }
    }

    private static func value(
        for column: OutputColumn,
        row: SourceRow,
        table: SourceTable?,
        cameraValues: CameraAutoFillValues,
        qValue: String
    ) throws -> String {
        if column.kind == .systemGenerated {
            guard let systemField = column.systemField else {
                throw OutputGenerationError.missingSystemField(column.name)
            }

            switch systemField {
            case .cameraName:
                return cameraValues.cameraName ?? ""
            case .cameraAngle:
                return cameraValues.cameraAngle ?? ""
            case .q:
                return qValue
            }
        }

        guard let sourceHeaderName = column.sourceHeaderID else {
            if column.kind == .template {
                return ""
            }

            throw OutputGenerationError.unmappedColumn(column.name)
        }

        return sourceValue(named: sourceHeaderName, in: row, table: table)
    }

    private static func sourceValue(
        named headerName: String,
        in row: SourceRow,
        table: SourceTable?
    ) -> String {
        guard
            let table,
            let header = table.headers.first(where: { $0.name == headerName }),
            header.columnIndex < row.values.count
        else {
            return ""
        }

        return row.values[header.columnIndex]
    }
}
