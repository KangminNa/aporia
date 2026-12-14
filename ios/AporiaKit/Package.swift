// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "AporiaKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [.library(name: "AporiaKit", targets: ["AporiaKit"])],
    targets: [
        .target(name: "AporiaKit"),
        .testTarget(name: "AporiaKitTests", dependencies: ["AporiaKit"]),
    ]
)
