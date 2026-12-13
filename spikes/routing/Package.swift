// swift-tools-version: 6.0
// Spike V-29: A* on OpenStreetMap data. Not part of the app; see docs/SPIKE-ROUTING.md.
import PackageDescription

let package = Package(
    name: "RoutingSpike",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "RoutingSpike"),
        .executableTarget(name: "spike", dependencies: ["RoutingSpike"]),
        .testTarget(name: "RoutingSpikeTests", dependencies: ["RoutingSpike"]),
    ]
)
