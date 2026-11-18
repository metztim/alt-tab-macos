import Foundation

/// tccd can answer "denied" for an app whose grant is intact. Measured at login on macOS 27: tccd ran out of file
/// descriptors for 5s (`Too many open files`), could not open AltTab's bundle to match its code requirement, and
/// denied Accessibility; the grant read as allowed again right after, with no `com.apple.tcc.access.changed` post.
/// So a denial of a grant we already had only counts once it has lasted `window`. Owned by the serial permissions queue.
struct PermissionDenialConfirmation {
    enum Verdict: Equatable {
        case granted
        case unconfirmed(recheckIn: TimeInterval)
        case confirmed
    }

    static let window = TimeInterval(6)
    static let recheckInterval = TimeInterval(2)
    private var deniedSince: TimeInterval?

    /// `now` is monotonic (`ProcessInfo.systemUptime`).
    mutating func read(denied: Bool, at now: TimeInterval) -> Verdict {
        guard denied else {
            deniedSince = nil
            return .granted
        }
        let since = deniedSince ?? now
        deniedSince = since
        let remaining = Self.window - (now - since)
        return remaining <= 0 ? .confirmed : .unconfirmed(recheckIn: min(Self.recheckInterval, remaining))
    }
}
