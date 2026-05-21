// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FloatClock",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "FloatClockCore", targets: ["FloatClockCore"]),
        .executable(name: "FloatClock", targets: ["FloatClock"]),
        .executable(name: "FloatClockCoreTestRunner", targets: ["FloatClockCoreTestRunner"])
    ],
    targets: [
        .target(name: "FloatClockCore"),
        .executableTarget(name: "FloatClock", dependencies: ["FloatClockCore"]),
        .executableTarget(name: "FloatClockCoreTestRunner", dependencies: ["FloatClockCore"])
    ]
)
