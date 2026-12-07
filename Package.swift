// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppleSay",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AppleSayCore", targets: ["AppleSayCore"]),
        .executable(name: "AppleSay", targets: ["AppleSay"])
    ],
    dependencies: [
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.10.1")
    ],
    targets: [
        .target(name: "AppleSayCore"),
        .executableTarget(
            name: "AppleSay",
            dependencies: [
                "AppleSayCore",
                .product(name: "Sparkle", package: "Sparkle")
            ],
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])
            ]
        ),
        .testTarget(name: "AppleSayCoreTests", dependencies: ["AppleSayCore"])
    ],
    swiftLanguageModes: [.v6]
)
