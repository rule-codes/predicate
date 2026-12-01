// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "predicate",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Predicate", targets: ["Predicate"])
    ],
    traits: [
        .trait(name: "Logic", description: "Ternary evaluation of optional inputs"),
        .trait(name: "Contramap", description: "Borrowed input adaptation"),
        .trait(name: "Always", description: "Constant predicates"),
        .trait(name: "Optic", description: "Borrowed focus evaluation"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/logic", branch: "main"),
        .package(url: "https://github.com/rule-codes/contramap", branch: "main"),
        .package(url: "https://github.com/rule-codes/always", branch: "main"),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
    ],
    targets: [
        .target(
            name: "Predicate",
            dependencies: [
                .product(name: "Logic", package: "logic"),
                .product(name: "Contramap", package: "contramap"),
                .product(name: "Always", package: "always"),
                .product(name: "Optic", package: "optic"),
            ]
        ),
        .testTarget(
            name: "Predicate Tests",
            dependencies: [
                .target(name: "Predicate")
            ]
        ),
        .testTarget(
            name: "Always Predicate Tests",
            dependencies: [.target(name: "Predicate")]
        ),
        .testTarget(
            name: "Contramap Predicate Tests",
            dependencies: [.target(name: "Predicate")]
        ),
        .testTarget(
            name: "Optic Predicate Tests",
            dependencies: [.target(name: "Predicate")]
        ),
        .testTarget(
            name: "Swift Predicate Tests",
            dependencies: [.target(name: "Predicate")]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
