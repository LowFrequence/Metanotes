// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MetaNotesApp",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "MetaNotesApp", targets: ["MetaNotesApp"])
    ],
    targets: [
        .executableTarget(name: "MetaNotesApp"),
        .testTarget(
            name: "MetaNotesAppTests",
            dependencies: ["MetaNotesApp"]
        )
    ]
)
