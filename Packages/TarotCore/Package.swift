// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TarotCore",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "TarotCore",
            targets: ["TarotCore"]
        ),
    ],
    dependencies: [
        .package(path: "../TarotKit"),
    ],
    targets: [
        .target(
            name: "TarotCore",
            dependencies: [
                .product(name: "TarotKit", package: "TarotKit"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .testTarget(
            name: "TarotCoreTests",
            dependencies: [
                "TarotCore",
                .product(name: "TarotKit", package: "TarotKit"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
    ]
)
