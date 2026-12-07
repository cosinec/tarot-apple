// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TarotKit",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(
            name: "TarotKit",
            targets: ["TarotKit"]
        ),
    ],
    targets: [
        .target(
            name: "TarotKit",
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
        .testTarget(
            name: "TarotKitTests",
            dependencies: ["TarotKit"],
            swiftSettings: [
                .swiftLanguageMode(.v6),
            ]
        ),
    ]
)
