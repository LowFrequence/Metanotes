import Foundation

/// Applies the locked mapping order: exact headers first, then only the
/// explicitly approved semantic suggestions. Suggestions remain editable.
enum SourceHeaderMapper {
    static func apply(
        to outputColumns: [OutputColumn],
        sourceHeaders: [SourceHeader],
        sourceTables: [SourceTable] = [],
        clipNameHeaderName: String? = nil
    ) -> [OutputColumn] {
        let availableNames = Set(sourceHeaders.map(\.name))
        let automaticNames = automaticHeaderNames(
            sourceHeaders: sourceHeaders,
            sourceTables: sourceTables
        )

        return outputColumns.map { column in
            guard column.kind != .systemGenerated else { return column }

            if let selectedHeader = column.sourceHeaderID,
               availableNames.contains(selectedHeader) {
                return column
            }

            var mappedColumn = column

            // Raw exact match always has priority over every suggestion rule.
            if availableNames.contains(column.name) {
                mappedColumn.sourceHeaderID = column.name
                return mappedColumn
            }

            if column.name == "Clip Name or Filename",
               let clipNameHeaderName,
               automaticNames.contains(clipNameHeaderName) {
                mappedColumn.sourceHeaderID = clipNameHeaderName
                return mappedColumn
            }

            mappedColumn.sourceHeaderID = semanticSuggestion(
                for: column.name,
                candidateNames: automaticNames,
                sourceTables: sourceTables
            )
            return mappedColumn
        }
    }

    private static func automaticHeaderNames(
        sourceHeaders: [SourceHeader],
        sourceTables: [SourceTable]
    ) -> Set<String> {
        guard let firstTable = sourceTables.first, sourceTables.count > 1 else {
            return Set(sourceHeaders.map(\.name))
        }

        let firstNames = Set(firstTable.headers.map(\.name))
        return sourceTables.dropFirst().reduce(firstNames) { commonNames, table in
            commonNames.intersection(table.headers.map(\.name))
        }
    }

    private static func semanticSuggestion(
        for outputName: String,
        candidateNames: Set<String>,
        sourceTables: [SourceTable]
    ) -> String? {
        guard let field = SemanticField(outputName: outputName) else { return nil }

        let candidates = candidateNames.compactMap { candidateName -> Candidate? in
            let normalizedCandidate = normalize(candidateName)
            guard let aliasScore = field.aliasScore(for: normalizedCandidate) else {
                return nil
            }

            let valueEvidence = field.valueEvidence(
                for: candidateName,
                in: sourceTables
            )
            return Candidate(
                name: candidateName,
                score: aliasScore + (valueEvidence > 0 ? 10 : 0)
            )
        }

        guard let best = candidates.max(by: { $0.score < $1.score }),
              candidates.filter({ $0.score == best.score }).count == 1 else {
            return nil
        }

        return best.name
    }

    private static func normalize(_ value: String) -> String {
        value
            .lowercased()
            .unicodeScalars
            .map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
            .reduce(into: "") { result, character in
                if character == " " {
                    if !result.hasSuffix(" ") { result.append(character) }
                } else {
                    result.append(character)
                }
            }
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private struct Candidate {
        let name: String
        let score: Int
    }

    private enum SemanticField {
        case whiteBalance
        case nativeResolution
        case cameraTilt
        case cameraRoll
        case nativeISO

        init?(outputName: String) {
            switch normalize(outputName) {
            case "white balance": self = .whiteBalance
            case "native resolution": self = .nativeResolution
            case "camera tilt angle": self = .cameraTilt
            case "camera roll angle": self = .cameraRoll
            case "native iso": self = .nativeISO
            default: return nil
            }
        }

        func aliasScore(for candidate: String) -> Int? {
            switch self {
            case .whiteBalance:
                return exactOrTokenScore(
                    candidate,
                    exact: ["wb", "wb clip", "white balance", "whitebalance"],
                    tokenGroups: [["white", "balance"], ["wb"]]
                )
            case .nativeResolution:
                return exactOrTokenScore(
                    candidate,
                    exact: ["resolution", "native resolution", "frame size"],
                    tokenGroups: [["resolution"], ["size"]]
                )
            case .cameraTilt:
                return exactOrTokenScore(
                    candidate,
                    exact: ["camera tilt", "camera tilt angle", "tilt"],
                    tokenGroups: [["camera", "tilt"], ["tilt"]]
                )
            case .cameraRoll:
                return exactOrTokenScore(
                    candidate,
                    exact: ["camera roll", "camera roll angle", "roll"],
                    tokenGroups: [["camera", "roll"], ["roll"]]
                )
            case .nativeISO:
                return exactOrTokenScore(
                    candidate,
                    exact: ["iso", "native iso", "ei", "ei iso", "ei iso clip"],
                    tokenGroups: [["iso"], ["ei"]]
                )
            }
        }

        func valueEvidence(for headerName: String, in tables: [SourceTable]) -> Int {
            guard !tables.isEmpty else { return 0 }

            return tables.reduce(0) { total, table in
                guard let header = table.headers.first(where: { $0.name == headerName }) else {
                    return total
                }

                return total + table.rows.reduce(0) { count, row in
                    guard row.values.indices.contains(header.columnIndex),
                          matchesValuePattern(row.values[header.columnIndex]) else {
                        return count
                    }
                    return count + 1
                }
            }
        }

        private func matchesValuePattern(_ value: String) -> Bool {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)

            switch self {
            case .whiteBalance:
                return trimmed.range(of: #"^\d+(?:\.\d+)?\s*K$"#, options: .regularExpression) != nil
            case .nativeResolution:
                return trimmed.range(of: #"^\d+\s*[x×]\s*\d+$"#, options: .regularExpression) != nil
            case .nativeISO:
                return trimmed.range(of: #"^\d+(?:\.\d+)?$"#, options: .regularExpression) != nil
            case .cameraTilt, .cameraRoll:
                return trimmed.range(of: #"^-?\d+(?:\.\d+)?(?:\s*°)?$"#, options: .regularExpression) != nil
            }
        }

        private func exactOrTokenScore(
            _ candidate: String,
            exact: Set<String>,
            tokenGroups: [[String]]
        ) -> Int? {
            if exact.contains(candidate) { return 100 }
            let candidateTokens = candidate.split(separator: " ")
            guard tokenGroups.contains(where: { tokens in
                tokens.allSatisfy { candidateTokens.contains(Substring($0)) }
            }) else {
                return nil
            }
            return 70
        }
    }
}
