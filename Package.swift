// swift-tools-version:5.9
// The app's logic as a plain Swift package, so its tests also run on Linux without a Mac.
// The iPhone app itself is built from project.yml.
import PackageDescription

let package = Package(
    name: "NamesCore",
    targets: [
        .target(name: "NamesCore", path: "Core"),
        .testTarget(name: "NamesCoreTests", dependencies: ["NamesCore"], path: "Tests"),
    ]
)
