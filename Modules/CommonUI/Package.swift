// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "CommonUI",
  platforms: [.iOS(.v27)],
  products: [
    .library(
      name: "CommonUI",
      targets: ["CommonUI"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/lorenzofiamingo/swiftui-cached-async-image", exact: "2.1.1")
  ],
  targets: [
    .target(
      name: "CommonUI",
      dependencies: [
        .product(name: "CachedAsyncImage", package: "swiftui-cached-async-image")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
