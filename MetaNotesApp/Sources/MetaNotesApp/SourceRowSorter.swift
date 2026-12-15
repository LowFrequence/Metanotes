import Foundation

struct ClipSortKey: Equatable {
    let cameraLetter: String
    let rollNumber: Int
    let clipNumber: Int
    let originalClipName: String
}

struct SourceRowSortResult: Equatable {
    let sortedRows: [SourceRow]
    let unparsedRows: [SourceRow]
}

enum ClipNameParser {
    private static let pattern = try! NSRegularExpression(
        pattern: "^([A-Za-z])[^0-9]*([0-9]+)[^A-Za-z0-9]*C([0-9]+)",
        options: []
    )

    static func parse(_ clipName: String) -> ClipSortKey? {
        let fullRange = NSRange(clipName.startIndex..., in: clipName)
        guard let match = pattern.firstMatch(in: clipName, options: [], range: fullRange) else {
            return nil
        }

        guard
            let cameraRange = Range(match.range(at: 1), in: clipName),
            let rollRange = Range(match.range(at: 2), in: clipName),
            let clipRange = Range(match.range(at: 3), in: clipName),
            let rollNumber = Int(clipName[rollRange]),
            let clipNumber = Int(clipName[clipRange])
        else {
            return nil
        }

        let cameraLetter = String(clipName[cameraRange]).uppercased()
        return ClipSortKey(
            cameraLetter: cameraLetter,
            rollNumber: rollNumber,
            clipNumber: clipNumber,
            originalClipName: clipName
        )
    }
}

enum SourceRowSorter {
    static func sort(rows: [SourceRow], clipNameColumnIndex: Int) -> SourceRowSortResult {
        guard clipNameColumnIndex >= 0 else {
            return SourceRowSortResult(sortedRows: rows, unparsedRows: rows)
        }

        var parsedRows: [(row: SourceRow, key: ClipSortKey)] = []
        var unparsedRows: [SourceRow] = []

        for row in rows {
            guard clipNameColumnIndex < row.values.count,
                  let key = ClipNameParser.parse(row.values[clipNameColumnIndex]) else {
                unparsedRows.append(row)
                continue
            }
            parsedRows.append((row: row, key: key))
        }

        parsedRows.sort { left, right in
            if left.key.cameraLetter != right.key.cameraLetter {
                return left.key.cameraLetter < right.key.cameraLetter
            }
            if left.key.rollNumber != right.key.rollNumber {
                return left.key.rollNumber < right.key.rollNumber
            }
            if left.key.clipNumber != right.key.clipNumber {
                return left.key.clipNumber < right.key.clipNumber
            }
            if left.key.originalClipName != right.key.originalClipName {
                return left.key.originalClipName < right.key.originalClipName
            }
            return left.row.id < right.row.id
        }

        return SourceRowSortResult(
            sortedRows: parsedRows.map(\.row) + unparsedRows,
            unparsedRows: unparsedRows
        )
    }
}
