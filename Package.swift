// swift-tools-version:5.9
import PackageDescription

// 版本号与 xcframework 内的版本 / GitHub Release tag 保持一致。
// 每次发版：先跑 scripts/make_spm_release.sh 生成 zip 与 checksum，
// 再上传 zip 到同名 Release，脚本会同步下面两行。
let version = "4.8.2"
let checksum = "71480f5fb3fc1affe30b13505522c14398d726bd42625a14e32d536e17f517d0"

let package = Package(
    name: "rtcsdk_ios_library",
    platforms: [
        .iOS("9.0")
    ],
    products: [
        // 使用者：.product(name: "RTCSDK_IOS", package: "rtcsdk_ios_library")
        .library(name: "RTCSDK_IOS", targets: ["RTCSDK_IOS"])
    ],
    targets: [
        .binaryTarget(
            name: "RTCSDK_IOS",
            url: "https://github.com/crproject007/rtcsdk_ios_library/releases/download/\(version)/RTCSDK_IOS.xcframework.zip",
            checksum: checksum
        )
    ]
)
