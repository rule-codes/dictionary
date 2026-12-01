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
