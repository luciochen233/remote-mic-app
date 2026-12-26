import Foundation

/// This fork has no update feed of its own. The feed in Info.plist belongs to the
/// official app: installing an update from it would replace this build and drop
/// the fork-only features, such as the backup microphone modes.
///
/// While this is false, Sparkle is never started and the update controls are hidden.
/// Set it to true only together with a feed and signing key owned by this fork.
enum ForkUpdatePolicy {
    static let updatesEnabled = false
}
