// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Chrome",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "ChromeCore", targets: ["ChromeCore"]),
        .library(name: "ChromeGlass", targets: ["ChromeGlass"]),
        .library(name: "ChromeStorage", targets: ["ChromeStorage"])
    ],
    targets: [
        .target(
            name: "ChromeCore",
            path: "Sources/ChromeCore",
            exclude: [
                "README.md",
                "Runtime",
                "Storage",
                // AVAudioSession monitoring is an iOS/Objective-C++ tweak adapter.
                // Keep it in the Theos target, not the portable C++ core package.
                "Audio/ChromeAudioSessionMonitor.mm"
            ],
            sources: ["AutoMix", "Audio"],
            publicHeadersPath: ".",
            cxxSettings: [.headerSearchPath(".")]
        ),
        .target(
            name: "ChromeGlass",
            path: "Sources/ChromeGlass",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("UIKit"), .linkedFramework("QuartzCore")]
        ),
        .target(
            name: "ChromeStorage",
            path: "Sources/ChromeCore/Storage",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("Foundation")]
        ),
        .executableTarget(
            name: "ChromeCoreTests",
            dependencies: ["ChromeCore"],
            path: "Tests/ChromeCoreTests",
            cxxSettings: [.headerSearchPath("../../Sources/ChromeCore")]
        )
    ],
    cxxLanguageStandard: .cxx17
)
