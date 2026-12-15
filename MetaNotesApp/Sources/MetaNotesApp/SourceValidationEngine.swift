import Foundation

struct SourceValidationResult: Equatable {
    let preparedRows: [SourceRow]
    let issues: [ValidationIssue]
    let fileStates: [String: FileValidationState]
}

enum SourceValidationEngine {
    private struct RowRecord {
        let row: SourceRow
        let clipName: String
        let sortKey: ClipSortKey?
    }

    static func validate(
        tables: [SourceTable],
        configuration: SourceValidationConfiguration
    ) -> SourceValidationResult {
        var issues: [ValidationIssue] = []
        var records: [RowRecord] = []
        var fileStates = Dictionary(
            uniqueKeysWithValues: tables.map { ($0.sheet.sourceFileID, FileValidationState.passed) }
        )

        for table in tables {
            guard let clipNameIndex = headerIndex(
                named: configuration.clipNameHeaderName,
                in: table.headers
            ) else {
                issues.append(
                    ValidationIssue(
                        severity: .blocking,
                        message: "Missing clip name header: \(configuration.clipNameHeaderName)",
                        sourceFileID: table.sheet.sourceFileID,
                        sourceSheetID: table.sheet.id
                    )
                )
                continue
            }

            for row in table.rows {
                let clipName = value(at: clipNameIndex, in: row)
                let sortKey = ClipNameParser.parse(clipName)
                records.append(
                    RowRecord(
                        row: row,
                        clipName: clipName,
                        sortKey: sortKey
                    )
                )

                if clipName.isEmpty || sortKey == nil {
                    issues.append(
                        ValidationIssue(
                            severity: .blocking,
                            message: "Clip name could not be parsed: \(clipName.isEmpty ? "blank" : clipName)",
                            sourceFileID: row.sourceFileID,
                            sourceSheetID: row.sheetID,
                            rowIDs: [row.id]
                        )
                    )
                }
            }
        }

        let duplicateCandidates = records.filter { !$0.clipName.isEmpty }
        let projectedRows = duplicateCandidates.map { record in
            SourceRow(
                sourceFileID: record.row.sourceFileID,
                sheetID: record.row.sheetID,
                rowNumber: record.row.rowNumber,
                values: [record.clipName] + comparedValues(
                    for: record.row,
                    table: tables.first { $0.sheet.id == record.row.sheetID },
                    names: configuration.comparedHeaderNames
                )
            )
        }

        let comparedColumnIndices = configuration.comparedHeaderNames.indices.map { $0 + 1 }
        let duplicateResult = try? DuplicateValidator.validate(
            rows: projectedRows,
            clipNameColumnIndex: 0,
            comparedColumnIndices: comparedColumnIndices
        )
        if let duplicateResult {
            for group in duplicateResult.blockingGroups {
                appendDuplicateIssues(for: group, to: &issues)
            }
        }

        let blockedFileIDs = Set(issues.compactMap(\.sourceFileID))
        for fileID in blockedFileIDs {
            fileStates[fileID] = .blocked
        }

        let originalRowsByID = Dictionary(uniqueKeysWithValues: records.map { ($0.row.id, $0.row) })
        let deduplicatedIDs: Set<String>
        if let duplicateResult {
            deduplicatedIDs = Set(duplicateResult.deduplicatedRows.map(\.id))
        } else {
            deduplicatedIDs = Set(records.map { $0.row.id })
        }

        let retainedRecords = records.filter { deduplicatedIDs.contains($0.row.id) }
        let sortedRecords = retainedRecords.sorted { left, right in
            guard let leftKey = left.sortKey, let rightKey = right.sortKey else {
                if left.sortKey != nil { return true }
                if right.sortKey != nil { return false }
                return left.row.id < right.row.id
            }
            return compare(leftKey, rightKey, leftRowID: left.row.id, rightRowID: right.row.id)
        }

        return SourceValidationResult(
            preparedRows: sortedRecords.compactMap { originalRowsByID[$0.row.id] },
            issues: issues,
            fileStates: fileStates
        )
    }

    private static func headerIndex(named name: String, in headers: [SourceHeader]) -> Int? {
        headers.first { $0.name == name }?.columnIndex
    }

    private static func value(at index: Int, in row: SourceRow) -> String {
        index < row.values.count ? row.values[index] : ""
    }

    private static func comparedValues(
        for row: SourceRow,
        table: SourceTable?,
        names: [String]
    ) -> [String] {
        guard let table else { return names.map { _ in "" } }
        return names.map { name in
            guard let index = headerIndex(named: name, in: table.headers) else { return "" }
            return value(at: index, in: row)
        }
    }

    private static func appendDuplicateIssues(
        for group: DuplicateGroup,
        to issues: inout [ValidationIssue]
    ) {
        let fileIDs = Set(group.rows.map(\.sourceFileID)).sorted()

        for fileID in fileIDs {
            let rows = group.rows.filter { $0.sourceFileID == fileID }
            let counterpartIDs = fileIDs.filter { $0 != fileID }
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Duplicate clip differs from another source: \(group.clipName)",
                    sourceFileID: fileID,
                    sourceSheetID: rows.first?.sheetID,
                    rowIDs: rows.map(\.id),
                    counterpartSourceFileIDs: counterpartIDs
                )
            )
        }
    }

    private static func compare(
        _ left: ClipSortKey,
        _ right: ClipSortKey,
        leftRowID: String,
        rightRowID: String
    ) -> Bool {
        if left.cameraLetter != right.cameraLetter { return left.cameraLetter < right.cameraLetter }
        if left.rollNumber != right.rollNumber { return left.rollNumber < right.rollNumber }
        if left.clipNumber != right.clipNumber { return left.clipNumber < right.clipNumber }
        if left.originalClipName != right.originalClipName { return left.originalClipName < right.originalClipName }
        return leftRowID < rightRowID
    }
}
