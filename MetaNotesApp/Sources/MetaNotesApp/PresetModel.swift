import Foundation

struct SavedPreset: Codable, Equatable {
    let id: UUID
    let name: String
    let columns: [SavedPresetColumn]

    init(id: UUID = UUID(), name: String = "Standard Shot Log", columns: [OutputColumn]) {
        self.id = id
        self.name = name
        self.columns = columns.map(SavedPresetColumn.init)
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case columns
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try container.decode(String.self, forKey: .name)
        columns = try container.decode([SavedPresetColumn].self, forKey: .columns)
    }
}

struct SavedPresetColumn: Codable, Equatable {
    let id: String
    let name: String
    let sourceHeaderID: String?
    let isRequired: Bool
    let kind: OutputColumnKind
    let systemField: SystemGeneratedField?

    init(_ column: OutputColumn) {
        id = column.id
        name = column.name
        sourceHeaderID = column.sourceHeaderID
        isRequired = column.isRequired
        kind = column.kind
        systemField = column.systemField
    }

    func outputColumn(availableSourceHeaderNames: Set<String>) -> OutputColumn {
        OutputColumn(
            id: id,
            name: name,
            sourceHeaderID: sourceHeaderID.flatMap { availableSourceHeaderNames.contains($0) ? $0 : nil },
            isRequired: isRequired,
            kind: kind,
            systemField: systemField
        )
    }
}
