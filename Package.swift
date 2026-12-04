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
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring", "Shared"]),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Dictionary",
            dependencies: [
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Protocol", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .target(
            name: "Dictionary Ordered",
            dependencies: [
                .target(name: "Dictionary"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Shared", package: "buffer"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory Allocator Protocol", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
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
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Storage", package: "storage"),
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
