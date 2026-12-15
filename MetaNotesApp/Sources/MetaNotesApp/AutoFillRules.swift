import Foundation

enum QValueRule {
    static func isValid(_ value: String?) -> Bool {
        normalizedDigits(from: value) != .invalid
    }

    static func outputValue(for value: String?) -> String? {
        guard case .value(let digits) = normalizedDigits(from: value) else { return nil }
        return digits.count == 1 ? "0\(digits)" : digits
    }

    private enum NormalizedValue: Equatable {
        case empty
        case value(String)
        case invalid
    }

    private static func normalizedDigits(from value: String?) -> NormalizedValue {
        guard let value else { return .empty }

        let digits = value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "Q", with: "", options: [.caseInsensitive, .anchored])

        if digits.isEmpty { return .empty }
        let isASCIIDigits = digits.unicodeScalars.allSatisfy { (48...57).contains($0.value) }
        guard digits.count <= 3, isASCIIDigits else { return .invalid }
        return .value(digits)
    }
}

struct CameraAutoFillValues: Equatable {
    let cameraName: String?
    let cameraAngle: String?
}

enum CameraAutoFillRule {
    static func values(for clipName: String) -> CameraAutoFillValues {
        let cameraLetter = firstCameraLetter(in: clipName)
        return CameraAutoFillValues(cameraName: cameraLetter, cameraAngle: cameraLetter)
    }

    private static func firstCameraLetter(in clipName: String) -> String? {
        guard let scalar = clipName.unicodeScalars.first else { return nil }
        let isUppercaseLetter = (65...90).contains(scalar.value)
        let isLowercaseLetter = (97...122).contains(scalar.value)
        guard isUppercaseLetter || isLowercaseLetter else { return nil }
        return String(UnicodeScalar(scalar.value)!).uppercased()
    }
}
