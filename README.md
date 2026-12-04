# predicate

Use this package when you need a reusable yes/no test over a value, including a borrowed `~Copyable` or `~Escapable` one. You can combine tests with Boolean operators, lift them over sequences, optionals, projections and optic folds, and pass them to `Swift.Sequence` matching operations. Start from `Predicate<T>`. For three-valued results, use `swift-logic` (`Logic.Ternary.Protocol`). For the projection and fold types themselves, use `swift-contramap` (`Contramap<Source, Target, Failure>`) and `swift-optic` (`Optic<Source, Target, Focus, Replacement>.Fold`).

## Laws

- A `Predicate<T>` is just its closure. Nothing is cached: every call borrows the input and evaluates again, so a value, including a `~Copyable` one, can be tested any number of times.
- The Boolean combinators form a Boolean algebra over the closure results. `and` and `or` are commutative and associative, and each distributes over the other. `xor` is commutative and associative. `negated` is an involution. De Morgan's laws hold. A predicate `and` its complement rejects every value, and a predicate `or` its complement accepts every value. `always` is the identity of `and`, and `never` is the identity of `or`. `nand`, `nor`, `implies` and `iff` are equal to `!(a && b)`, `!(a || b)`, `!a || b` and `!(a ^ b)`.
- `and`, `or`, `nand`, `nor` and `implies` short-circuit: the second operand is not evaluated once the first one decides the result. `xor` and `iff` always evaluate both operands.
- On an empty sequence, `all` and `none` are true and `any` is false. Each one stops at the first element that decides the result. On a single-pass sequence, that consumes the elements up to and including the deciding one, and the rest stay unread. `allSatisfy`, `contains(where:)` and `first(where:)` behave exactly like their standard-library closure versions.
- `optional(default:)` returns `true` for `nil` when the default is `.accepted` and `false` when it is `.rejected`, and does not evaluate the wrapped predicate.
- Under the `Logic` trait, applying a predicate to a `T?` gives `.unknown` for `nil`, and `.true` or `.false` otherwise. The Boolean combinators are two-valued, so a composed predicate applied to `nil` is `.unknown` as a whole. To get strong Kleene semantics, apply each predicate to its own optional input and combine the resulting `Logic.Ternary.Protocol` values.
- A pullback, `init(_:satisfying:)`, calls the projection exactly once per evaluation and evaluates the inner predicate once on the result.
- `init(allSatisfying:in:)` is true for a fold with no focus, and `init(anySatisfying:in:)` is false. The fold still visits every focus. Once the result is decided, the predicate is no longer evaluated on the remaining foci. The fold's own `Bool` return value is ignored.
- `always` and `never` ignore their input.
