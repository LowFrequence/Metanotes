import Foundation

enum CSVReadError: LocalizedError {
    case emptyFile
    case invalidUTF8
    case unterminatedQuotedField

    var errorDescription: String? {
        switch self {
        case .emptyFile:
            "The CSV file is empty."
        case .invalidUTF8:
            "The CSV value is not valid UTF-8."
        case .unterminatedQuotedField:
            "The CSV file contains an unterminated quoted field."
        }
    }
}

struct RawCSVReader {
    func readRecords(from url: URL, limit: Int? = nil) throws -> [[String]] {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }

        var records: [[String]] = []
        var currentRecord = Data()
        var isInsideQuotes = false
        var quoteIsPending = false
        var hasPendingRecordBytes = false

        while let chunk = try handle.read(upToCount: 64 * 1024), !chunk.isEmpty {
            for byte in chunk {
                if quoteIsPending {
                    if byte == 0x22 {
                        currentRecord.append(byte)
                        hasPendingRecordBytes = true
                        quoteIsPending = false
                        continue
                    }

                    isInsideQuotes = false
                    quoteIsPending = false
                }

                if byte == 0x22 {
                    currentRecord.append(byte)
                    hasPendingRecordBytes = true
                    if isInsideQuotes {
                        quoteIsPending = true
                    } else {
                        isInsideQuotes = true
                    }
                } else if byte == 0x0A && !isInsideQuotes {
                    if currentRecord.last == 0x0D {
                        currentRecord.removeLast()
                    }
                    records.append(try parseRecord(currentRecord))
                    currentRecord.removeAll(keepingCapacity: true)
                    hasPendingRecordBytes = false

                    if let limit, records.count >= limit {
                        return records
                    }
                } else {
                    currentRecord.append(byte)
                    hasPendingRecordBytes = true
                }
            }
        }

        if quoteIsPending {
            isInsideQuotes = false
        }
        if isInsideQuotes {
            throw CSVReadError.unterminatedQuotedField
        }

        if currentRecord.last == 0x0D {
            currentRecord.removeLast()
        }
        if hasPendingRecordBytes {
            records.append(try parseRecord(currentRecord))
        }

        guard !records.isEmpty else { throw CSVReadError.emptyFile }
        return records
    }

    private func parseRecord(_ record: Data) throws -> [String] {
        let bytes = Array(record)
        var fields: [String] = []
        var field = Data()
        var isInsideQuotes = false
        var index = 0

        while index < bytes.count {
            let byte = bytes[index]

            if isInsideQuotes {
                if byte == 0x22 {
                    if index + 1 < bytes.count, bytes[index + 1] == 0x22 {
                        field.append(byte)
                        index += 2
                    } else {
                        isInsideQuotes = false
                        index += 1
                    }
                } else {
                    field.append(byte)
                    index += 1
                }
                continue
            }

            switch byte {
            case 0x22:
                isInsideQuotes = true
                index += 1
            case 0x2C:
                fields.append(try decode(field))
                field.removeAll(keepingCapacity: true)
                index += 1
            default:
                field.append(byte)
                index += 1
            }
        }

        if isInsideQuotes {
            throw CSVReadError.unterminatedQuotedField
        }

        fields.append(try decode(field))
        return fields
    }

    private func decode(_ field: Data) throws -> String {
        guard let value = String(data: field, encoding: .utf8) else {
            throw CSVReadError.invalidUTF8
        }
        return value
    }
}
