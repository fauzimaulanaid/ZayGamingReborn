// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "Home",
  platforms: [.iOS(.v27)],
  products: [
    .library(
      name: "Home",
      targets: ["Home"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-Core-Module.git", branch: "main"),
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-CommonUI-Module.git", branch: "main"),
    .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.12.2"))
  ],
  targets: [
    .target(
      name: "Home",
      dependencies: [
        .product(name: "Core", package: "ZayGamingReborn-Core-Module"),
        .product(name: "CommonUI", package: "ZayGamingReborn-CommonUI-Module"),
        "Alamofire"
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
