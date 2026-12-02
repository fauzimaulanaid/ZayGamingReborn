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
    .package(path: "../Core"),
    .package(path: "../CommonUI"),
    .package(url: "https://github.com/Alamofire/Alamofire.git", .upToNextMajor(from: "5.12.2"))
  ],
  targets: [
    .target(
      name: "Home",
      dependencies: [
        "Core",
        "CommonUI",
        "Alamofire"
      ],
      swiftSettings: [
        .enableUpcomingFeature("ApproachableConcurrency"),
      ]
    ),
  ]
)
