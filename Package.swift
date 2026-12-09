// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "rtcsdk_ios_library",
    platforms: [
        .iOS("9.0")
    ],
    products: [
        .library(
            name: "RTCSDK_IOS",
            targets: ["RTCSDK_IOS"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "RTCSDK_IOS",
            url: "https://github.com/crbase/rtcsdk_ios_library/releases/download/4.8.2/RTCSDK_IOS.xcframework.zip",
            checksum: "71480f5fb3fc1affe30b13505522c14398d726bd42625a14e32d536e17f517d0"
        )
    ]
)
