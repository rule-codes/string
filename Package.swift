// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "string",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "String",
            targets: ["String"]
        ),
        .library(
            name: "String Standard Library Integration",
            targets: ["String Standard Library Integration"]
        ),
        .library(
            name: "String ASCII",
            targets: ["String ASCII"]
        ),
        .library(
            name: "String Test Support",
            targets: ["String Test Support"]
        ),
    ],
    traits: [
        .trait(
            name: "ASCII",
            description: "String ASCII: platform-native code units as hexadecimal digits in ASCII's letter case"
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/span",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "String",
            dependencies: [
                .product(name: "Memory", package: "memory"),
                .product(name: "Span", package: "span"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "String Test Support",
            dependencies: [
                .target(name: "String")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "String Tests",
            dependencies: [
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Span", package: "span"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "String"),
                .target(name: "String Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "String Standard Library Integration",
            dependencies: [
                .target(name: "String")
            ]
        ),
        .target(
            name: "String ASCII",
            dependencies: [
                .target(name: "String"),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["ASCII"])),
            ]
        ),
        .testTarget(
            name: "String ASCII Tests",
            dependencies: [
                .target(name: "String ASCII"),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["ASCII"])),
                .product(name: "ASCII Grammar", package: "ascii", condition: .when(traits: ["ASCII"])),
            ]
        ),
        .testTarget(
            name: "String Standard Library Integration Tests",
            dependencies: [
                .target(name: "String Standard Library Integration")
            ]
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
