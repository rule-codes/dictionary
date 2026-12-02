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
        .library(
            name: "Dictionary",
            targets: ["Dictionary"]
        ),
        .library(
            name: "Dictionary Standard Library Integration",
            targets: ["Dictionary Standard Library Integration"]
        ),
        .library(
            name: "Dictionary Apple Foundation Integration",
            targets: ["Dictionary Apple Foundation Integration"]
        ),
        .library(
            name: "Dictionary Ordered Core",
            targets: ["Dictionary Ordered Core"]
        ),
        .library(
            name: "Dictionary Ordered",
            targets: ["Dictionary Ordered"]
        ),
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
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/buffer-ring", branch: "main"),
    ],
    targets: [
        .target(
            name: "Dictionary",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
            ]
        ),
        .target(
            name: "Dictionary Standard Library Integration",
            dependencies: [.target(name: "Dictionary")]
        ),
        .target(
            name: "Dictionary Apple Foundation Integration",
            dependencies: [
                .target(name: "Dictionary"),
                .target(name: "Dictionary Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "Dictionary Tests",
            dependencies: [
                .target(name: "Dictionary"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Hash Table Test Support", package: "hash-table"),
            ]
        ),
        .target(
            name: "Dictionary Ordered Core",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .target(name: "Dictionary"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Store", package: "store"),
            ],
            path: "Sources/Dictionary Ordered Core"
        ),
        .target(
            name: "Dictionary Ordered",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .target(name: "Dictionary Ordered Core"),
                .target(name: "Dictionary"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
            ],
            path: "Sources/Dictionary Ordered"
        ),
        .testTarget(
            name: "Dictionary Ordered Tests",
            dependencies: [
                .target(name: "Dictionary Ordered"),
                .product(
                    name: "Hash Table Test Support",
                    package: "hash-table"
                ),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(name: "Memory", package: "memory"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Primitive", package: "buffer-linear"),
            ],
            path: "Tests/Dictionary Ordered Tests"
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
