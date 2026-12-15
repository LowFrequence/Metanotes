import Foundation

struct OutputVerificationResult: Equatable {
    let issues: [ValidationIssue]

    var passed: Bool {
        issues.isEmpty
    }
}

enum OutputVerificationEngine {
    static func verify(
        expectedRows: [SourceRow],
        generatedRows: [GeneratedOutputRow],
        outputColumns: [OutputColumn]
    ) -> OutputVerificationResult {
        var issues: [ValidationIssue] = []

        for column in outputColumns where column.kind == .added && !column.isMapped {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Output column is not mapped: \(column.name)"
                )
            )
        }

        if expectedRows.count != generatedRows.count {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Output row count does not match prepared source rows. Expected \(expectedRows.count), got \(generatedRows.count)."
                )
            )
        }

        let expectedIDs = Set(expectedRows.map(\.id))
        let generatedIDs = Set(generatedRows.map(\.sourceRowID))
        let expectedRowsByID = Dictionary(uniqueKeysWithValues: expectedRows.map { ($0.id, $0) })

        let missingIDs = expectedIDs.subtracting(generatedIDs)
        if !missingIDs.isEmpty {
            appendCoverageIssues(
                message: "Prepared source row is missing from generated output.",
                rowIDs: missingIDs,
                rowsByID: expectedRowsByID,
                to: &issues
            )
        }

        let unexpectedIDs = generatedIDs.subtracting(expectedIDs)
        if !unexpectedIDs.isEmpty {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Generated output contains an unexpected source row.",
                    rowIDs: unexpectedIDs.sorted()
                )
            )
        }

        let generatedGroups = Dictionary(grouping: generatedRows, by: \.sourceRowID)
        for (rowID, rows) in generatedGroups where rows.count > 1 {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Generated output contains a duplicate source row.",
                    rowIDs: [rowID]
                )
            )
        }

        for row in generatedRows where row.values.count != outputColumns.count {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: "Generated output column count does not match the template.",
                    rowIDs: [row.sourceRowID]
                )
            )
        }

        return OutputVerificationResult(issues: issues)
    }

    private static func appendCoverageIssues(
        message: String,
        rowIDs: Set<String>,
        rowsByID: [String: SourceRow],
        to issues: inout [ValidationIssue]
    ) {
        let rowsByFile = Dictionary(grouping: rowIDs.compactMap { rowsByID[$0] }, by: \.sourceFileID)
        for (sourceFileID, rows) in rowsByFile {
            issues.append(
                ValidationIssue(
                    severity: .blocking,
                    message: message,
                    sourceFileID: sourceFileID,
                    sourceSheetID: rows.first?.sheetID,
                    rowIDs: rows.map(\.id).sorted()
                )
            )
        }
    }
}
