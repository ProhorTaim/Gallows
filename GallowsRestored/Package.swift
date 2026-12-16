// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Gallows",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "Gallows", targets: ["Gallows"]),
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.0.0"),
    ],
    targets: [
        .target(
            name: "Gallows",
            exclude: [
                "GallowsApp.swift",
                "AppDelegate.swift",
                "Views"
            ],
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseDatabase", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk"),
                .product(name: "FirebaseInAppMessaging", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseInstallations", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCore", package: "firebase-ios-sdk"),
            ],
            resources: [
                .process("Resources"),
            ]
        ),
        .testTarget(
            name: "GallowsTests",
            dependencies: ["Gallows"]
        ),
    ]
)