import Foundation
import XCTest

@testable import AgentSessionManager

@MainActor
final class PaneAppearanceSettingsTests: XCTestCase {
    private let filename = "pane-appearance-settings.json"
    private var subdirectory = ""
    private var appSupport: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appending(path: subdirectory, directoryHint: .isDirectory)
    }

    override func setUp() async throws {
        try await super.setUp()
        subdirectory = "pane-appearance-test-\(UUID().uuidString)"
        PersistenceHelpers.overrideAppSupportSubdirectory = subdirectory
        try FileManager.default.createDirectory(at: appSupport, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: appSupport)
        PersistenceHelpers.overrideAppSupportSubdirectory = nil
        try await super.tearDown()
    }

    func testSavedInRangeOpacityRoundTrips() throws {
        let saved = SettingsPersistence.save(
            SettingsPersistence.PaneAppearanceConfig(inactivePaneOpacity: 0.3),
            to: filename
        )
        XCTAssertTrue(saved)

        let restored = try XCTUnwrap(
            SettingsPersistence.load(SettingsPersistence.PaneAppearanceConfig.self, from: filename)
        )
        XCTAssertEqual(restored.inactivePaneOpacity, 0.3, accuracy: 0.000_001)
    }

    func testMissingKeyFallsBackToDefault() throws {
        XCTAssertEqual(
            try decodedOpacity(json: "{}"), SettingsPersistence.PaneAppearanceConfig.defaultInactivePaneOpacity,
            accuracy: 0.000_001)
    }

    func testNonNumericValueFallsBackToDefault() throws {
        XCTAssertEqual(
            try decodedOpacity(json: #"{"inactivePaneOpacity":"abc"}"#),
            SettingsPersistence.PaneAppearanceConfig.defaultInactivePaneOpacity, accuracy: 0.000_001)
    }

    func testValueBelowRangeFallsBackToDefault() throws {
        XCTAssertEqual(
            try decodedOpacity(json: #"{"inactivePaneOpacity":0.05}"#),
            SettingsPersistence.PaneAppearanceConfig.defaultInactivePaneOpacity, accuracy: 0.000_001)
    }

    func testValueAboveRangeFallsBackToDefault() throws {
        XCTAssertEqual(
            try decodedOpacity(json: #"{"inactivePaneOpacity":1.5}"#),
            SettingsPersistence.PaneAppearanceConfig.defaultInactivePaneOpacity, accuracy: 0.000_001)
    }

    private func decodedOpacity(json: String) throws -> Double {
        try Data(json.utf8).write(to: appSupport.appending(path: filename))
        let config = try XCTUnwrap(
            SettingsPersistence.load(SettingsPersistence.PaneAppearanceConfig.self, from: filename)
        )
        return config.inactivePaneOpacity
    }
}
