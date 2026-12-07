// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TarotFeatures",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "TarotFeatures", targets: ["TarotFeatures"]),
    ],
    dependencies: [
        .package(path: "../TarotKit"),
        .package(path: "../TarotCore"),
        .package(path: "../TarotDesignSystem"),
    ],
    targets: [
        .target(
            name: "TarotFeatures",
            dependencies: [
                .product(name: "TarotKit", package: "TarotKit"),
                .product(name: "TarotCore", package: "TarotCore"),
                .product(name: "TarotDesignTokens", package: "TarotDesignSystem"),
                .product(name: "TarotDesignSystem", package: "TarotDesignSystem"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .testTarget(
            name: "TarotFeaturesTests",
            dependencies: [
                "TarotFeatures",
                .product(name: "TarotCore", package: "TarotCore"),
                .product(name: "TarotKit", package: "TarotKit"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
    ]
)
