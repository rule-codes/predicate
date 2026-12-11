extension Predicate where T: ~Copyable & ~Escapable {
    public enum Verdict: Sendable, Hashable {
        case accepted
        case rejected
    }
}
