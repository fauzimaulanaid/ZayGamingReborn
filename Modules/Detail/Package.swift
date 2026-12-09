// swift-tools-version: 6.4

import PackageDescription

let package = Package(
  name: "Detail",
  platforms: [.iOS(.v27)],
  products: [
    .library(
      name: "Detail",
      targets: ["Detail"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-Core-Module.git", branch: "main"),
    .package(url: "https://github.com/fauzimaulanaid/ZayGamingReborn-CommonUI-Module.git", branch: "main"),
    .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.12.2"))
  ],
  targets: [
    .target(
      name: "Detail",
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
