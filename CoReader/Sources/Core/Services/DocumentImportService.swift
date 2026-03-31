import Foundation

struct ImportedDocument {
    let originalFileName: String
    let localFilePath: String
    let suggestedTitle: String
    let fileSize: Int64
    let rawContent: String
}

enum DocumentImportError: LocalizedError {
    case unsupportedFileType
    case unreadableContent

    var errorDescription: String? {
        switch self {
        case .unsupportedFileType:
            return "Only .txt files are supported in this MVP."
        case .unreadableContent:
            return "The selected file could not be read as text."
        }
    }
}

struct DocumentImportService {
    private let fileManager = FileManager.default

    func importTextDocument(from sourceURL: URL) throws -> ImportedDocument {
        guard sourceURL.pathExtension.lowercased() == "txt" else {
            throw DocumentImportError.unsupportedFileType
        }

        let didStartAccessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let documentsDirectory = try fileManager.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let booksDirectory = documentsDirectory.appendingPathComponent("ImportedBooks", isDirectory: true)
        try fileManager.createDirectory(at: booksDirectory, withIntermediateDirectories: true, attributes: nil)

        let fileName = sourceURL.lastPathComponent
        let destinationURL = booksDirectory.appendingPathComponent("\(UUID().uuidString)-\(fileName)")
        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }
        try fileManager.copyItem(at: sourceURL, to: destinationURL)

        let rawContent = try readTextContent(at: destinationURL)
        let attributes = try fileManager.attributesOfItem(atPath: destinationURL.path)
        let fileSize = (attributes[.size] as? NSNumber)?.int64Value ?? 0

        return ImportedDocument(
            originalFileName: fileName,
            localFilePath: destinationURL.path,
            suggestedTitle: sourceURL.deletingPathExtension().lastPathComponent,
            fileSize: fileSize,
            rawContent: rawContent
        )
    }

    private func readTextContent(at url: URL) throws -> String {
        if let utf8 = try? String(contentsOf: url, encoding: .utf8) {
            return utf8
        }
        if let unicode = try? String(contentsOf: url, encoding: .unicode) {
            return unicode
        }
        throw DocumentImportError.unreadableContent
    }
}
