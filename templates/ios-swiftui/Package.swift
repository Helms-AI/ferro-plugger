// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FerroPluggerIOS",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(
            name: "FerroPluggerIOS",
            targets: ["FerroPluggerIOS"]
        ),
    ],
    targets: [
        .target(
            name: "FerroPluggerIOS"
        ),
    ]
)
