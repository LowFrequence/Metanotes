import Foundation

struct DuplicateGroup: Equatable {
    let clipName: String
    let rows: [SourceRow]
    let comparedColumnIndices: [Int]

    var isExactMatch: Bool {
        guard let firstRow = rows.first else { return true }

        let firstValues = comparedValues(for: firstRow)
        return rows.dropFirst().allSatisfy {
            comparedValues(for: $0) == firstValues
        }
    }

    private func comparedValues(for row: SourceRow) -> [String?] {
        comparedColumnIndices.map { index in
            index < row.values.count ? row.values[index] : nil
        }
    }
}

struct DuplicateValidationResult: Equatable {
    let deduplicatedRows: [SourceRow]
    let groups: [DuplicateGroup]

    var blockingGroups: [DuplicateGroup] {
        groups.filter { !$0.isExactMatch }
    }
}

enum DuplicateValidationError: Error, Equatable {
    case invalidClipNameColumnIndex
    case invalidComparedColumnIndex(Int)
}

enum DuplicateValidator {
    static func validate(
        rows: [SourceRow],
        clipNameColumnIndex: Int,
        comparedColumnIndices: [Int]
    ) throws -> DuplicateValidationResult {
        guard clipNameColumnIndex >= 0 else {
            throw DuplicateValidationError.invalidClipNameColumnIndex
        }

        guard comparedColumnIndices.allSatisfy({ $0 >= 0 }) else {
            let invalidIndex = comparedColumnIndices.first(where: { $0 < 0 }) ?? -1
            throw DuplicateValidationError.invalidComparedColumnIndex(invalidIndex)
        }

        var groupedRows: [String: [SourceRow]] = [:]
        var groupOrder: [String] = []

        for row in rows {
            guard clipNameColumnIndex < row.values.count else {
                throw DuplicateValidationError.invalidClipNameColumnIndex
            }

            let clipName = row.values[clipNameColumnIndex]
            if groupedRows[clipName] == nil {
                groupOrder.append(clipName)
                groupedRows[clipName] = []
            }
            groupedRows[clipName, default: []].append(row)
        }

        let groups = groupOrder.compactMap { clipName -> DuplicateGroup? in
            guard let rows = groupedRows[clipName], rows.count > 1 else { return nil }
            return DuplicateGroup(
                clipName: clipName,
                rows: rows,
                comparedColumnIndices: comparedColumnIndices
            )
        }

        var deduplicatedRows: [SourceRow] = []
        var keptDuplicateGroupIDs = Set<String>()

        for row in rows {
            let clipName = row.values[clipNameColumnIndex]
            guard let group = groups.first(where: { $0.clipName == clipName }) else {
                deduplicatedRows.append(row)
                continue
            }

            if group.isExactMatch {
                if keptDuplicateGroupIDs.insert(group.clipName).inserted {
                    deduplicatedRows.append(row)
                }
            } else {
                deduplicatedRows.append(row)
            }
        }

        return DuplicateValidationResult(
            deduplicatedRows: deduplicatedRows,
            groups: groups
        )
    }
}
