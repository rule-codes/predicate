public struct Predicate<T: ~Copyable & ~Escapable> {

    public var evaluate: (borrowing T) -> Bool

    @inlinable
    public init(_ evaluate: @escaping (borrowing T) -> Bool) {
        self.evaluate = evaluate
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public func callAsFunction(_ value: borrowing T) -> Bool {
        evaluate(value)
    }
}

#if Always
    public import Always

    extension Predicate where T: ~Copyable & ~Escapable {
        @inlinable
        public init(_ constant: Always<Bool>) {
            self.init { _ in constant.value }
        }

        @inlinable
        public static var always: Predicate { .init(Always(true)) }

        @inlinable
        public static var never: Predicate { .init(Always(false)) }
    }
#endif

#if Contramap
    public import Contramap

    extension Predicate where T: ~Copyable & ~Escapable {

        @inlinable
        public init<Focus: ~Copyable>(
            _ projection: Contramap<T, Focus, Never>,
            satisfying predicate: Predicate<Focus>
        ) {
            self.init { source in
                let projected = projection(source)
                return predicate(projected)
            }
        }
    }

    extension Predicate where T: ~Copyable {
        @inlinable
        public static func pullback<U: ~Copyable & ~Escapable>(
            _ predicate: Predicate,
            _ project: @escaping (borrowing U) -> T
        ) -> Predicate<U> {
            Predicate<U> { source in predicate(project(source)) }
        }

        @inlinable
        public func pullback<U: ~Copyable & ~Escapable>(
            _ project: @escaping (borrowing U) -> T
        ) -> Predicate<U> {
            Self.pullback(self, project)
        }
    }

    extension Predicate {
        @inlinable
        public static func pullback<U>(_ predicate: Predicate, _ keyPath: KeyPath<U, T>) -> Predicate<U> {
            Predicate<U> { predicate($0[keyPath: keyPath]) }
        }

        @inlinable
        public func pullback<U>(_ keyPath: KeyPath<U, T>) -> Predicate<U> {
            Self.pullback(self, keyPath)
        }
    }
#endif

#if Logic
    public import Logic

    extension Predicate {

        @inlinable
        public static func callAsFunction<L: Logic.Ternary.`Protocol`>(
            _ predicate: Predicate,
            _ value: T?
        ) -> L {
            guard let value else { return .unknown }
            return predicate.evaluate(value) ? .true : .false
        }

        @inlinable
        public func callAsFunction<L: Logic.Ternary.`Protocol`>(_ value: T?) -> L {
            Self.callAsFunction(self, value)
        }
    }
#endif

#if Optic
    public import Optic

    extension Predicate where T: ~Copyable & ~Escapable {

        @inlinable
        public init<
            Target: ~Copyable & ~Escapable,
            Focus: ~Copyable & ~Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            allSatisfying predicate: Predicate<Focus>,
            in fold: Optic<T, Target, Focus, Replacement>.Fold
        ) {
            self.init { source in
                var accepted = true
                _ = fold(source) { focus in
                    if accepted { accepted = predicate(focus) }
                }
                return accepted
            }
        }

        @inlinable
        public init<
            Target: ~Copyable & ~Escapable,
            Focus: ~Copyable & ~Escapable,
            Replacement: ~Copyable & ~Escapable
        >(
            anySatisfying predicate: Predicate<Focus>,
            in fold: Optic<T, Target, Focus, Replacement>.Fold
        ) {
            self.init { source in
                var accepted = false
                _ = fold(source) { focus in
                    if !accepted { accepted = predicate(focus) }
                }
                return accepted
            }
        }
    }
#endif

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func negated(_ predicate: Predicate) -> Predicate {
        Predicate { !predicate.evaluate($0) }
    }

    @inlinable
    public var negated: Predicate {
        Self.negated(self)
    }

    @inlinable
    public static prefix func ! (predicate: Predicate) -> Predicate {
        Self.negated(predicate)
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func and(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Predicate { lhs.evaluate($0) && rhs.evaluate($0) }
    }

    @inlinable
    public func and(_ other: Predicate) -> Predicate {
        Self.and(self, other)
    }

    @inlinable
    public static func && (lhs: Predicate, rhs: Predicate) -> Predicate {
        Self.and(lhs, rhs)
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func or(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Predicate { lhs.evaluate($0) || rhs.evaluate($0) }
    }

    @inlinable
    public func or(_ other: Predicate) -> Predicate {
        Self.or(self, other)
    }

    @inlinable
    public static func || (lhs: Predicate, rhs: Predicate) -> Predicate {
        Self.or(lhs, rhs)
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func xor(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Predicate { lhs.evaluate($0) != rhs.evaluate($0) }
    }

    @inlinable
    public func xor(_ other: Predicate) -> Predicate {
        Self.xor(self, other)
    }

    @inlinable
    public static func ^ (lhs: Predicate, rhs: Predicate) -> Predicate {
        Self.xor(lhs, rhs)
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func nand(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Predicate { !lhs.evaluate($0) || !rhs.evaluate($0) }
    }

    @inlinable
    public static func nor(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Predicate { !lhs.evaluate($0) && !rhs.evaluate($0) }
    }

    @inlinable
    public func nand(_ other: Predicate) -> Predicate {
        Self.nand(self, other)
    }

    @inlinable
    public func nor(_ other: Predicate) -> Predicate {
        Self.nor(self, other)
    }
}

extension Predicate where T: ~Copyable & ~Escapable {

    @inlinable
    public static func implies(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Self.or(Self.negated(lhs), rhs)
    }

    @inlinable
    public static func iff(_ lhs: Predicate, _ rhs: Predicate) -> Predicate {
        Self.negated(Self.xor(lhs, rhs))
    }

    @inlinable
    public func implies(_ other: Predicate) -> Predicate {
        Self.implies(self, other)
    }

    @inlinable
    public func iff(_ other: Predicate) -> Predicate {
        Self.iff(self, other)
    }

}

extension Predicate {

    @inlinable
    public static func optional(_ predicate: Predicate, default verdict: Verdict) -> Predicate<T?> {
        Predicate<T?> { value in
            guard let value else { return verdict == .accepted }
            return predicate.evaluate(value)
        }
    }

    @available(*, deprecated, message: "rewrite: optional($0, default: $1 ? .accepted : .rejected)")
    @inlinable
    public static func optional(_ predicate: Predicate, default defaultValue: Bool) -> Predicate<T?> {
        Self.optional(predicate, default: defaultValue ? .accepted : .rejected)
    }

    @inlinable
    public func optional(default verdict: Verdict) -> Predicate<T?> {
        Self.optional(self, default: verdict)
    }

    @available(*, deprecated, message: "rewrite: optional(default: $0 ? .accepted : .rejected)")
    @inlinable
    public func optional(default defaultValue: Bool) -> Predicate<T?> {
        self.optional(default: defaultValue ? .accepted : .rejected)
    }
}

extension Predicate {

    @inlinable
    public static func all<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Predicate<S> { $0.allSatisfy(predicate) }
    }

    @available(*, deprecated, renamed: "all(_:)")
    @inlinable
    public static func forAll<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Self.all(predicate)
    }

    @inlinable
    public static func any<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Predicate<S> { $0.contains(where: predicate) }
    }

    @available(*, deprecated, renamed: "any(_:)")
    @inlinable
    public static func forAny<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Self.any(predicate)
    }

    @inlinable
    public static func none<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Predicate<S> { !$0.contains(where: predicate) }
    }

    @available(*, deprecated, renamed: "none(_:)")
    @inlinable
    public static func forNone<S: Swift::Sequence>(_ predicate: Predicate) -> Predicate<S>
    where S.Element == T {
        Self.none(predicate)
    }

    @inlinable
    public func all<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        Self.all(self)
    }

    @available(*, deprecated, renamed: "all()")
    @inlinable
    public func forAll<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        self.all()
    }

    @inlinable
    public func any<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        Self.any(self)
    }

    @available(*, deprecated, renamed: "any()")
    @inlinable
    public func forAny<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        self.any()
    }

    @inlinable
    public func none<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        Self.none(self)
    }

    @available(*, deprecated, renamed: "none()")
    @inlinable
    public func forNone<S: Swift::Sequence>() -> Predicate<S> where S.Element == T {
        self.none()
    }
}
