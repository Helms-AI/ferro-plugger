// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FerroPluggerSwiftUI",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(
            name: "FerroPluggerSwiftUI",
            targets: ["FerroPluggerSwiftUI"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "FerroPluggerSwiftUI"
        ),
        .testTarget(
            name: "FerroPluggerSwiftUITests",
            dependencies: ["FerroPluggerSwiftUI"]
        ),
    ]
)
