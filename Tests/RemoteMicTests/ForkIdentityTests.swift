import CryptoKit
import Foundation
import Testing
@testable import RemoteMic

/// Guards the ways this fork must differ from upstream, so that merging upstream
/// cannot quietly bring back the official artwork or the official update feed.
struct ForkIdentityTests {
    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()

    /// SHA-256 of the official files that LOGO-LICENSE.md and the upstream photo notice cover.
    private static let officialArtwork = [
        "AppIcon.png": "3061fdc5e3ca43d1801e9c07a0b25207b1d2d3da5e31ff799d77a1c38d9128bf",
        "AppIcon.icns": "faeaede5b238bd8e0dd8142c65e25686f7927b8388dcfd28b9d58e0688d7e66f",
        "AppIcon-intel.png": "569101880e6c10654fdc9eec208cd104a3f5eefb9ae32d8a3fe981620a84da5a",
        "AppIcon-intel.icns": "2862f7405887d4722e32866fad3e22951086f620f4fe3afffdbd13cf97684977",
        "AppIcons/faceted-duck.png": "569101880e6c10654fdc9eec208cd104a3f5eefb9ae32d8a3fe981620a84da5a",
        "AppIcons/standard.png": "35604410493950b560914bd7e566dd7679ade50023cd16bd2dbc4e9aaaeb436b",
        "RC001-remote-photo.png": "a42b65c701bc249cba4e080604f1e775ed3c0b4da8e73f809d0e180b8622d3fa",
        "RC003-remote-photo.png": "f2d1e558ba1d05a746c78442e0b2d7e4a4f8df50a282d6bff8b02aadda03878b",
    ]

    @Test func bundledArtworkIsNotTheOfficialArtwork() throws {
        let official = Set(Self.officialArtwork.values)
        for name in Self.officialArtwork.keys {
            let data = try Data(contentsOf: Self.root.appendingPathComponent("Resources/\(name)"))
            let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            #expect(!official.contains(digest), "Resources/\(name) is the official file; run scripts/generate-fork-artwork.swift")
        }
    }

    @Test func officialUpdateFeedStaysOff() throws {
        #expect(!ForkUpdatePolicy.updatesEnabled)

        let source = try String(
            contentsOf: Self.root.appendingPathComponent("Sources/RemoteMic/RemoteMicApp.swift"),
            encoding: .utf8
        )
        for entryPoint in [
            "private func configureUpdater() {",
            "private func observeUpdatePreferences() {",
            "private func startUpdaterIfNeeded() {",
            "private func performUpdateCheck(_ purpose: UpdateCheckCoordinator.Purpose) {",
        ] {
            let start = try #require(source.range(of: entryPoint)).upperBound
            let firstLine = source[start...].split(separator: "\n").first ?? ""
            #expect(firstLine.contains("guard ForkUpdatePolicy.updatesEnabled"), "\(entryPoint) must check ForkUpdatePolicy first")
        }
    }
}
