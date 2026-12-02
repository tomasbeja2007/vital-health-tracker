// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "VitalCore",
    platforms: [.iOS("26.0"), .macOS(.v14)],
    products: [
        .library(name: "VitalCore", targets: ["VitalCore"])
    ],
    targets: [
        .target(name: "VitalCore"),
        .testTarget(name: "VitalCoreTests", dependencies: ["VitalCore"])
    ]
)
