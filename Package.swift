// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "Atmosphere", platforms: [.macOS(.v13)], products: [.executable(name: "Atmosphere", targets: ["Atmosphere"])], targets: [.target(name: "FieldRenderer", publicHeadersPath: "include"), .executableTarget(name: "Atmosphere", dependencies: ["FieldRenderer"])], cxxLanguageStandard: .cxx17)
