// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "isJailBroken",
    platforms: [.iOS(.v13)],
    products: [.library(name: "IsJailBroken", targets: ["IsJailBroken"])],
    targets: [
        .target(name: "IsJailBroken"),
        .testTarget(name: "IsJailBrokenTests", dependencies: ["IsJailBroken"])
    ]
)
