import XCTest
@testable import CoReaderApp

@MainActor
final class TXTParserServiceTests: XCTestCase {
    func testDetectsChineseChapterHeadings() {
        let parser = TXTParserService()
        let content = """
        第1章 清晨

        第一段。

        第2章 夜晚

        第二段。
        """

        let result = parser.parse(content: content, title: "中文书")

        XCTAssertEqual(result.chapters.count, 2)
        XCTAssertTrue(result.detectedHeadings)
        XCTAssertEqual(result.chapters[0].title, "第1章 清晨")
        XCTAssertEqual(result.chapters[1].title, "第2章 夜晚")
    }

    func testDetectsEnglishChapterHeadings() {
        let parser = TXTParserService()
        let content = """
        Chapter 1 Arrival

        First paragraph.

        Chapter 2 Return

        Second paragraph.
        """

        let result = parser.parse(content: content, title: "English Book")

        XCTAssertEqual(result.chapters.count, 2)
        XCTAssertTrue(result.detectedHeadings)
        XCTAssertEqual(result.chapters[0].title, "Chapter 1 Arrival")
    }

    func testFallsBackToSingleChapterWhenNoHeadingsExist() {
        let parser = TXTParserService()
        let content = """
        First paragraph.

        Second paragraph.
        """

        let result = parser.parse(content: content, title: "Single Chapter")

        XCTAssertEqual(result.chapters.count, 1)
        XCTAssertFalse(result.detectedHeadings)
    }

    func testSplitsParagraphsCorrectly() {
        let parser = TXTParserService()
        let content = """
        First paragraph line 1.
        First paragraph line 2.

        Second paragraph.
        """

        let result = parser.parse(content: content, title: "Paragraphs")

        XCTAssertEqual(result.totalParagraphCount, 2)
        XCTAssertEqual(result.chapters[0].paragraphs[0].text, "First paragraph line 1.\nFirst paragraph line 2.")
        XCTAssertEqual(result.chapters[0].paragraphs[1].text, "Second paragraph.")
    }

    func testPreservesStableOrderingAndOffsets() {
        let parser = TXTParserService()
        let content = """
        Chapter 1

        Alpha

        Beta
        """

        let result = parser.parse(content: content, title: "Offsets")

        XCTAssertEqual(result.chapters[0].paragraphs.map(\.index), [0, 1])
        XCTAssertLessThan(result.chapters[0].paragraphs[0].textOffset, result.chapters[0].paragraphs[1].textOffset)
    }
}
