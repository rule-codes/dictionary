// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "dictionary",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Dictionary", targets: ["Dictionary"]),
        .library(name: "Dictionary Ordered", targets: ["Dictionary Ordered"]),
        .library(name: "Dictionary Persistent", targets: ["Dictionary Persistent"]),
    ],
    traits: [
        .trait(
            name: "Persistent",
            description: "Dictionary Persistent: a dictionary whose copies share what did not change"
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/hash-trie", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring", "Sharing"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/span", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Dictionary",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Dictionary Ordered",
            dependencies: [
                .target(name: "Dictionary"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Span", package: "span"),
                .product(name: "Store", package: "store"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Dictionary Persistent",
            dependencies: [
                .target(name: "Dictionary"),
                .product(name: "Hash Trie", package: "hash-trie", condition: .when(traits: ["Persistent"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["Persistent"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Persistent"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Persistent"])),
            ]
        ),
        .testTarget(
            name: "Dictionary Tests",
            dependencies: [
                .target(name: "Dictionary"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Hash Table Test Support", package: "hash-table"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .testTarget(
            name: "Dictionary Ordered Tests",
            dependencies: [
                .target(name: "Dictionary Ordered"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Hash Table Test Support", package: "hash-table"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .target(name: "Dictionary"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Dictionary Persistent Tests",
            dependencies: [
                .target(name: "Dictionary Persistent"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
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
