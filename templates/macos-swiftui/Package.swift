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
            name: "FerroPluggerSwiftUI",
            plugins: [.plugin(name: "BuildThemeEngine")]
        ),
        .plugin(name: "BuildThemeEngine", capability: .buildTool()),
        .testTarget(
            name: "FerroPluggerSwiftUITests",
            dependencies: ["FerroPluggerSwiftUI"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
