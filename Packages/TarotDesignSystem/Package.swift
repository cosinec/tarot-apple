// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TarotDesignSystem",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "TarotDesignTokens", targets: ["TarotDesignTokens"]),
        .library(name: "TarotDesignSystem", targets: ["TarotDesignSystem"]),
    ],
    dependencies: [
        .package(path: "../TarotKit"),
        .package(path: "../TarotCore"),
    ],
    targets: [
        .target(
            name: "TarotDesignTokens",
            dependencies: [
                .product(name: "TarotKit", package: "TarotKit"),
                .product(name: "TarotCore", package: "TarotCore"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .target(
            name: "TarotDesignSystem",
            dependencies: [
                "TarotDesignTokens",
                .product(name: "TarotKit", package: "TarotKit"),
                .product(name: "TarotCore", package: "TarotCore"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .testTarget(
            name: "TarotDesignSystemTests",
            dependencies: [
                "TarotDesignTokens",
                "TarotDesignSystem",
                .product(name: "TarotCore", package: "TarotCore"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
    ]
)
