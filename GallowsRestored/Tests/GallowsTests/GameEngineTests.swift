import XCTest
@testable import Gallows

@MainActor
final class GameEngineTests: XCTestCase {
    func testScoreStartsAt100() {
        let engine = GameEngine()
        XCTAssertEqual(engine.score, 100)
    }

    func testThemeCatalogContainsOriginalVisibleThemeNames() {
        let names = Set(ThemeCatalog.themes.map(\.name))
        XCTAssertTrue(names.contains("Птицы"))
        XCTAssertTrue(names.contains("Растения"))
        XCTAssertTrue(names.contains("Спорт"))
        XCTAssertTrue(names.contains("Химические элементы"))
    }

    func testIncorrectGuessReducesScoreByTen() {
        let engine = GameEngine()
        let theme = GameTheme(id: "test", name: "Test", words: ["КОТЛЕТА"])
        engine.start(theme: theme, word: "КОТЛЕТА")
        engine.guess("Ж")
        XCTAssertEqual(engine.score, 90)
    }

    func testMinimumScoreIsTen() {
        let engine = GameEngine()
        let theme = GameTheme(id: "test", name: "Test", words: ["КОТЛЕТА"])
        engine.start(theme: theme, word: "КОТЛЕТА")
        for _ in 0..<4 { engine.revealLetter() }
        for letter in ["Ж", "Х", "Щ", "Ш", "Ц", "Э"] {
            engine.guess(Character(letter))
        }
        XCTAssertEqual(engine.score, 10)
        XCTAssertTrue(engine.isLost)
    }

    func testCorrectLettersCompleteWord() {
        let engine = GameEngine()
        let theme = GameTheme(id: "test", name: "Test", words: ["КОТ"])
        engine.start(theme: theme, word: "КОТ")

        engine.guess("К")
        engine.guess("О")
        engine.guess("Т")

        XCTAssertTrue(engine.isWon)
        XCTAssertEqual(engine.maskedWord, "К О Т")
    }

    func testRepeatedGuessDoesNotIncreaseErrorCount() {
        let engine = GameEngine()
        let theme = GameTheme(id: "test", name: "Test", words: ["КОТ"])
        engine.start(theme: theme, word: "КОТ")

        engine.guess("Ж")
        engine.guess("Ж")

        XCTAssertEqual(engine.incorrectCount, 1)
        XCTAssertEqual(engine.score, 90)
    }

    func testHintsDeductFifteenPointsFromReconstructedFormula() {
        let engine = GameEngine()
        let theme = GameTheme(id: "test", name: "Test", words: ["КОТ"])
        engine.start(theme: theme, word: "КОТ")

        engine.revealLetter()

        XCTAssertEqual(engine.hintsUsed, 1)
        XCTAssertEqual(engine.score, 85)
    }
}
