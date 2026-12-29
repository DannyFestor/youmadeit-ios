// swift-tools-version: 6.4
import PackageDescription

let strictCompiler: [SwiftSetting] = [.treatAllWarnings(as: .error)]

let package = Package(
    name: "SyntaxChecker",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "syntax-checker", targets: ["syntax-checker"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0"),
    ],
    targets: [
        .target(
            name: "SyntaxCheck",
            dependencies: [
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ],
            swiftSettings: strictCompiler,
        ),
        .executableTarget(
            name: "syntax-checker",
            dependencies: ["SyntaxCheck"],
            swiftSettings: strictCompiler,
        ),
        .testTarget(
            name: "SyntaxCheckTests",
            dependencies: ["SyntaxCheck"],
            swiftSettings: strictCompiler,
        ),
    ],
    swiftLanguageModes: [.v6],
)
