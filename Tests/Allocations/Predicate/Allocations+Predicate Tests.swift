#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Predicate
    import Testing

    extension Allocations {
        // SAFETY: Both predicates are set once and never mutated; their closures capture nothing.
        nonisolated(unsafe) static let even = Predicate<Int> { $0 % 2 == 0 }
        // SAFETY: Set once and never mutated; its closure captures nothing.
        nonisolated(unsafe) static let positive = Predicate<Int> { $0 > 0 }

        @Test
        func `Predicate.callAsFunction(_:)`() {
            Self.record("Predicate.callAsFunction(_:)", expected: 0) { Benchmark.consume(Self.even(4)) }
        }

        @Test
        func `Predicate.negated(_:)`() {
            Self.record("Predicate.negated(_:)", expected: 0) { Benchmark.consume(Predicate<Int>.negated(Self.even)) }
        }

        @Test
        func `Predicate.negated`() {
            Self.record("Predicate.negated", expected: 0) { Benchmark.consume(Self.even.negated) }
        }

        @Test
        func `Predicate.prefix !(_:)`() {
            Self.record("Predicate.prefix !(_:)", expected: 0) { Benchmark.consume(!Self.even) }
        }

        @Test
        func `Predicate.and(_:_:)`() {
            Self.record("Predicate.and(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.and(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.and(_:)`() {
            Self.record("Predicate.and(_:)", expected: 0) { Benchmark.consume(Self.even.and(Self.positive)) }
        }

        @Test
        func `Predicate.&&(_:_:)`() {
            Self.record("Predicate.&&(_:_:)", expected: 0) { Benchmark.consume(Self.even && Self.positive) }
        }

        @Test
        func `Predicate.or(_:_:)`() {
            Self.record("Predicate.or(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.or(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.or(_:)`() {
            Self.record("Predicate.or(_:)", expected: 0) { Benchmark.consume(Self.even.or(Self.positive)) }
        }

        @Test
        func `Predicate.||(_:_:)`() {
            Self.record("Predicate.||(_:_:)", expected: 0) { Benchmark.consume(Self.even || Self.positive) }
        }

        @Test
        func `Predicate.xor(_:_:)`() {
            Self.record("Predicate.xor(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.xor(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.xor(_:)`() {
            Self.record("Predicate.xor(_:)", expected: 0) { Benchmark.consume(Self.even.xor(Self.positive)) }
        }

        @Test
        func `Predicate.^(_:_:)`() {
            Self.record("Predicate.^(_:_:)", expected: 0) { Benchmark.consume(Self.even ^ Self.positive) }
        }

        @Test
        func `Predicate.nand(_:_:)`() {
            Self.record("Predicate.nand(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.nand(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.nand(_:)`() {
            Self.record("Predicate.nand(_:)", expected: 0) { Benchmark.consume(Self.even.nand(Self.positive)) }
        }

        @Test
        func `Predicate.nor(_:_:)`() {
            Self.record("Predicate.nor(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.nor(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.nor(_:)`() {
            Self.record("Predicate.nor(_:)", expected: 0) { Benchmark.consume(Self.even.nor(Self.positive)) }
        }

        @Test
        func `Predicate.implies(_:_:)`() {
            Self.record("Predicate.implies(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.implies(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.implies(_:)`() {
            Self.record("Predicate.implies(_:)", expected: 0) { Benchmark.consume(Self.even.implies(Self.positive)) }
        }

        @Test
        func `Predicate.iff(_:_:)`() {
            Self.record("Predicate.iff(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.iff(Self.even, Self.positive)) }
        }

        @Test
        func `Predicate.iff(_:)`() {
            Self.record("Predicate.iff(_:)", expected: 0) { Benchmark.consume(Self.even.iff(Self.positive)) }
        }

        // CEILING: The optional predicate keeps the predicate and the verdict in one
        //   closure context.
        @Test
        func `Predicate.optional(_:default:)`() {
            Self.record("Predicate.optional(_:default:)", expected: 1) { Benchmark.consume(Predicate<Int>.optional(Self.even, default: .accepted)) }
        }

        // CEILING: The optional predicate keeps the predicate and the verdict in one
        //   closure context.
        @Test
        func `Predicate.optional(default:)`() {
            Self.record("Predicate.optional(default:)", expected: 1) { Benchmark.consume(Self.even.optional(default: .rejected)) }
        }

        @Test
        func `Predicate.all(_:)`() {
            Self.record("Predicate.all(_:)", expected: 0) { Benchmark.consume(Predicate<Int>.all(Self.even) as Predicate<[Int]>) }
        }

        @Test
        func `Predicate.all()`() {
            Self.record("Predicate.all()", expected: 0) { Benchmark.consume(Self.even.all() as Predicate<[Int]>) }
        }

        @Test
        func `Predicate.any(_:)`() {
            Self.record("Predicate.any(_:)", expected: 0) { Benchmark.consume(Predicate<Int>.any(Self.even) as Predicate<[Int]>) }
        }

        @Test
        func `Predicate.any()`() {
            Self.record("Predicate.any()", expected: 0) { Benchmark.consume(Self.even.any() as Predicate<[Int]>) }
        }

        @Test
        func `Predicate.none(_:)`() {
            Self.record("Predicate.none(_:)", expected: 0) { Benchmark.consume(Predicate<Int>.none(Self.even) as Predicate<[Int]>) }
        }

        @Test
        func `Predicate.none()`() {
            Self.record("Predicate.none()", expected: 0) { Benchmark.consume(Self.even.none() as Predicate<[Int]>) }
        }

        @Test
        func `Swift::Sequence.allSatisfy(_:)`() {
            Self.record("Swift::Sequence.allSatisfy(_:)", expected: 0) { Benchmark.consume((1...4).allSatisfy(Self.positive)) }
        }

        @Test
        func `Swift::Sequence.contains(where:)`() {
            Self.record("Swift::Sequence.contains(where:)", expected: 0) { Benchmark.consume((1...4).contains(where: Self.even)) }
        }

        @Test
        func `Swift::Sequence.first(where:)`() {
            Self.record("Swift::Sequence.first(where:)", expected: 0) { Benchmark.consume((1...4).first(where: Self.even)) }
        }

        // SAFETY: Set once and never mutated; its closure captures nothing.
        nonisolated(unsafe) static let identity = Contramap<Int, Int, Never> { $0 }
        // SAFETY: Set once and never mutated.
        nonisolated(unsafe) static let fold = Optic<Int, Int, Int, Int>.Fold.identity

        @Test
        func `Predicate.init(_:)`() {
            Self.record("Predicate.init(_:)", expected: 0) { Benchmark.consume(Predicate<Int>(Always(true))) }
        }

        // CEILING: The predicate keeps the projection and the predicate in one closure context.
        @Test
        func `Predicate.init(_:satisfying:)`() {
            Self.record("Predicate.init(_:satisfying:)", expected: 1) {
                Benchmark.consume(Predicate<Int>(Self.identity, satisfying: Self.even))
            }
        }

        @inline(never)
        static func multiple(of factor: Int) -> Predicate<Int> { Predicate<Int> { $0 % factor == 0 } }

        // CEILING: The predicate keeps the projection and the predicate in one closure context.
        @Test
        func `Predicate.pullback(_:_:)`() {
            let multiple = Self.multiple(of: 2)
            Self.record("Predicate.pullback(_: Predicate, _: (borrowing U) -> T)", expected: 1) {
                Benchmark.consume(Predicate<Int>.pullback(multiple) { (value: Int) in value + 1 })
            }
        }

        // CEILING: The predicate keeps the projection and the predicate in one closure context.
        @Test
        func `Predicate.pullback(_:)`() {
            let multiple = Self.multiple(of: 2)
            Self.record("Predicate.pullback(_: (borrowing U) -> T)", expected: 1) {
                Benchmark.consume(multiple.pullback { (value: Int) in value + 1 })
            }
        }

        @Test
        func `Predicate.callAsFunction(_:_:)`() {
            Self.record("Predicate.callAsFunction(_:_:)", expected: 0) { Benchmark.consume(Predicate<Int>.callAsFunction(Self.even, 4) as Bool?) }
        }

        // CEILING: The predicate keeps the fold and the predicate in one closure context.
        @Test
        func `Predicate.init(allSatisfying:in:)`() {
            Self.record("Predicate.init(allSatisfying:in:)", expected: 1) {
                Benchmark.consume(Predicate<Int>(allSatisfying: Self.even, in: Self.fold))
            }
        }

        // CEILING: The predicate keeps the fold and the predicate in one closure context.
        @Test
        func `Predicate.init(anySatisfying:in:)`() {
            Self.record("Predicate.init(anySatisfying:in:)", expected: 1) {
                Benchmark.consume(Predicate<Int>(anySatisfying: Self.even, in: Self.fold))
            }
        }
    }
#endif
