// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "Favorite",
  platforms: [.iOS(.v27)],
  products: [
    .library(
      name: "Favorite",
      targets: ["Favorite"]
    ),
  ],
  dependencies: [
    .package(path: "../Core"),
    .package(path: "../CommonUI"),
    .package(url: "https://github.com/realm/realm-swift.git", exact: "20.0.6")
  ],
  targets: [
    .target(
      name: "Favorite",
      dependencies: [
        "Core",
        "CommonUI",
        .product(name: "RealmSwift", package: "realm-swift")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
