import XCTest
@testable import DynamicKit

@MainActor
final class DynamicThemeTests: XCTestCase {
    func testRegistryHasBuiltInThemes() {
        let names = DynamicThemeRegistry.shared.registeredNames
        let expected: Set<String> = ["aurora", "sky", "water", "sunset", "forest", "embers"]
        for name in expected {
            XCTAssertTrue(names.contains(name), "\(name) should be registered by default")
        }
    }

    func testIsRegisteredReturnsTrueForBuiltIn() {
        XCTAssertTrue(DynamicThemeRegistry.shared.isRegistered("aurora"))
    }

    func testIsRegisteredReturnsFalseForUnknown() {
        XCTAssertFalse(DynamicThemeRegistry.shared.isRegistered("does-not-exist"))
    }

    func testPaletteHasColors() {
        let palettes = [
            Palette.aurora, Palette.sky, Palette.water,
            Palette.sunset, Palette.forest, Palette.embers
        ]
        for palette in palettes {
            XCTAssertFalse(palette.colors.isEmpty, "\(palette.name) palette should have colors")
        }
    }

    func testPaletteNamesMatchRegistry() {
        XCTAssertEqual(Palette.aurora.name, "aurora")
        XCTAssertEqual(Palette.sky.name, "sky")
        XCTAssertEqual(Palette.water.name, "water")
        XCTAssertEqual(Palette.sunset.name, "sunset")
        XCTAssertEqual(Palette.forest.name, "forest")
        XCTAssertEqual(Palette.embers.name, "embers")
    }
}
