// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PDFtoEPUBConverter",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "PDFtoEPUBConverter",
            targets: ["PDFtoEPUBConverter"]
        ),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "PDFtoEPUBConverter",
            dependencies: [],
            resources: [
                .process("Resources")
            ]
        ),
    ]
)
