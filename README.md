# rtcsdk_ios_library

RTC iOS SDK，以二进制动态库（XCFramework）形式分发，支持 Swift Package Manager 与 CocoaPods 集成。

| 项目 | 说明 |
| --- | --- |
| 模块名 | `RTCSDK_IOS` |
| 语言 | Objective-C，可直接在 Swift 工程中使用 |
| 支持架构 | 真机 `arm64`，模拟器 `arm64` / `x86_64` |
| 最低系统 | iOS 9.0 |
| 许可证 | MIT |

## Requirements

- Xcode 15.0 及以上
- iOS 9.0 及以上
- Swift 5.9 及以上（仅使用 Swift Package Manager 时）

## Installation

### Swift Package Manager

在 Xcode 中依次打开 `File > Add Package Dependencies…`，输入仓库地址：

```
https://github.com/crbase/rtcsdk_ios_library.git
```

`Dependency Rule` 选择 `Up to Next Major Version`，添加时勾选产品 `RTCSDK_IOS`。

也可以在 `Package.swift` 中声明：

```swift
dependencies: [
    .package(url: "https://github.com/crbase/rtcsdk_ios_library.git", from: "4.8.2")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "RTCSDK_IOS", package: "rtcsdk_ios_library")
        ]
    )
]
```

### CocoaPods

```ruby
pod 'rtcsdk_ios_library'
```

## Usage

Objective-C：

```objc
#import <RTCSDK_IOS/RTCSDK_IOS.h>
```

Swift：

```swift
import RTCSDK_IOS
```

公开接口见 `RTCSDK_IOS.framework/Headers` 目录下的头文件。

该库为动态库，依赖关系通过包清单声明。使用 Swift Package Manager 集成时，Xcode 会自动完成嵌入与签名，无需额外配置 `Embed & Sign`、系统框架或链接参数。

## License

MIT，详见 [LICENSE](LICENSE)。
