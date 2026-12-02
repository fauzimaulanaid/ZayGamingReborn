// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "About",
  platforms: [.iOS(.v27)],
  products: [
    .library(
      name: "About",
      targets: ["About"]
    ),
  ],
  dependencies: [],
  targets: [
    .target(
      name: "About",
      resources: [
        .process("Resources")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
