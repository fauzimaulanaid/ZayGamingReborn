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
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-Core-Module.git", branch: "main"),
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-CommonUI-Module.git", branch: "main"),
    .package(url: "https://github.com/realm/realm-swift.git", exact: "20.0.6")
  ],
  targets: [
    .target(
      name: "Favorite",
      dependencies: [
        .product(name: "Core", package: "ZayGamingReborn-Core-Module"),
        .product(name: "CommonUI", package: "ZayGamingReborn-CommonUI-Module"),
        .product(name: "RealmSwift", package: "realm-swift")
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
