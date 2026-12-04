extension Predicate where T: ~Copyable & ~Escapable {
    /// The result a predicate gives where it has no value to evaluate, such as `nil` in ``Predicate/optional(_:default:)``.
    public enum Verdict: Sendable, Hashable {
        /// The predicate accepts: the result is `true`.
        case accepted
        /// The predicate rejects: the result is `false`.
        case rejected
    }
}
