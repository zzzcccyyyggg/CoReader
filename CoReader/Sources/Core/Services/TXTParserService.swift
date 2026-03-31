import Foundation

struct TXTParserService {
    func parse(content: String, title: String) -> ParsedBookResult {
        let normalized = content
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        let lines = normalized.components(separatedBy: "\n")
        var runningOffset = 0
        var sections: [(title: String, offset: Int, lines: [(text: String, offset: Int)])] = []
        var currentTitle = title.isEmpty ? "Book" : title
        var currentOffset = 0
        var currentLines: [(text: String, offset: Int)] = []
        var detectedHeadings = false

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if isChapterHeading(trimmed) {
                detectedHeadings = true
                if !currentLines.isEmpty {
                    sections.append((title: currentTitle, offset: currentOffset, lines: currentLines))
                    currentLines = []
                }
                currentTitle = trimmed
                currentOffset = runningOffset
            } else {
                currentLines.append((text: line, offset: runningOffset))
            }
            runningOffset += line.count + 1
        }

        if !currentLines.isEmpty {
            sections.append((title: currentTitle, offset: currentOffset, lines: currentLines))
        }

        if sections.isEmpty {
            sections = [(title: title.isEmpty ? "Book" : title, offset: 0, lines: [(normalized, 0)])]
        }

        var globalParagraphIndex = 0
        let chapters = sections.enumerated().map { chapterIndex, section in
            ParsedChapter(
                id: UUID().uuidString,
                index: chapterIndex,
                title: section.title,
                textOffset: section.offset,
                paragraphs: buildParagraphs(
                    from: section.lines,
                    chapterIndex: chapterIndex,
                    globalParagraphIndex: &globalParagraphIndex
                )
            )
        }

        return ParsedBookResult(
            title: title.isEmpty ? "Untitled Book" : title,
            chapters: chapters,
            totalParagraphCount: globalParagraphIndex,
            detectedHeadings: detectedHeadings
        )
    }

    private func buildParagraphs(
        from lines: [(text: String, offset: Int)],
        chapterIndex: Int,
        globalParagraphIndex: inout Int
    ) -> [ParsedParagraph] {
        var paragraphs: [ParsedParagraph] = []
        var currentLines: [String] = []
        var currentOffset: Int?

        func flushParagraph() {
            let text = currentLines
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !text.isEmpty, let currentOffset else {
                currentLines.removeAll()
                return
            }

            let paragraph = ParsedParagraph(
                id: UUID().uuidString,
                chapterIndex: chapterIndex,
                index: globalParagraphIndex,
                text: text,
                textOffset: currentOffset
            )
            paragraphs.append(paragraph)
            globalParagraphIndex += 1
            currentLines.removeAll()
        }

        for line in lines {
            let trimmed = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                flushParagraph()
                currentOffset = nil
                continue
            }

            if currentOffset == nil {
                currentOffset = line.offset
            }
            currentLines.append(line.text)
        }

        flushParagraph()
        return paragraphs
    }

    private func isChapterHeading(_ line: String) -> Bool {
        guard !line.isEmpty else { return false }
        let patterns = [
            #"^第[\d一二三四五六七八九十百千零两]+[章节卷部回篇].*$"#,
            #"^Chapter\s+\d+.*$"#
        ]

        return patterns.contains { pattern in
            line.range(of: pattern, options: .regularExpression) != nil
        }
    }
}
