import Foundation

struct TemplateStructure: Equatable, Sendable {
    let titleRow: [String]
    let headerNames: [String]
}

enum TemplateStructureError: LocalizedError, Equatable {
    case missingTitleRow
    case invalidTitle(String)
    case emptyHeader(Int)
    case duplicateHeader(String)
    case missingVFXColumn

    var errorDescription: String? {
        switch self {
        case .missingTitleRow:
            "The template title row is missing."
        case .invalidTitle(let title):
            "Unexpected template title: \(title)"
        case .emptyHeader(let index):
            "The template contains an empty header at column \(index + 1)."
        case .duplicateHeader(let name):
            "The template contains a duplicate header: \(name)"
        case .missingVFXColumn:
            "The authoritative template must contain a VFX column."
        }
    }
}

enum ShotLogTemplateColumns {
    static let expectedTitle = "Shot Notes X Shot Log v4"

    static func make(from structure: TemplateStructure) throws -> [TemplateColumn] {
        guard let title = structure.titleRow.first else {
            throw TemplateStructureError.missingTitleRow
        }
        guard title == expectedTitle else {
            throw TemplateStructureError.invalidTitle(title)
        }

        var seenHeaders = Set<String>()
        for (index, name) in structure.headerNames.enumerated() {
            guard !name.isEmpty else {
                throw TemplateStructureError.emptyHeader(index)
            }
            guard seenHeaders.insert(name).inserted else {
                throw TemplateStructureError.duplicateHeader(name)
            }
        }
        guard seenHeaders.contains("VFX") else {
            throw TemplateStructureError.missingVFXColumn
        }

        return structure.headerNames.enumerated().map { index, name in
            let systemField = systemField(for: name)
            return TemplateColumn(
                id: "template-\(index)",
                name: name,
                isRequired: index < 2,
                kind: systemField == nil ? .template : .systemGenerated,
                systemField: systemField
            )
        }
    }

    private static func systemField(for name: String) -> SystemGeneratedField? {
        switch name {
        case "Camera Name": .cameraName
        case "Camera Angle": .cameraAngle
        case "Q": .q
        default: nil
        }
    }
}
