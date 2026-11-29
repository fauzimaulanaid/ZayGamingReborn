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
    .package(path: "../Core"),
    .package(path: "../CommonUI"),
    .package(path: "../Favorite"),
    .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.12.2"))
  ],
  targets: [
    .target(
      name: "Detail",
      dependencies: [
        "Core",
        "CommonUI",
        "Favorite",
        "Alamofire"
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
