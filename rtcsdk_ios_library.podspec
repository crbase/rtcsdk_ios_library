Pod::Spec.new do |spec|
  spec.name         = "rtcsdk_ios_library"
  spec.version      = "4.6.1"
  spec.summary      = "iOS native SDK"
  spec.description  = <<-DESC
  iOS native SDK for flutter or uniapp.
                   DESC
  spec.homepage     = "https://github.com/crproject007"
  spec.license      = "MIT"
  spec.license      = { :type => "MIT", :file => "LICENSE" }
  spec.author             = { "tom" => "134113800@qq.com" }
  spec.platform     = :ios, "9.0"
  spec.source       = { :git => "https://github.com/crproject007/rtcsdk_ios_library.git", :tag => "#{spec.version}" }
  spec.frameworks = "CoreServices", "Security", "AudioToolbox", "AVFoundation", "CoreMedia", "ExternalAccessory", "SystemConfiguration", "UIKit", "MobileCoreServices"
  spec.vendored_frameworks  = "Framework/RTCSDK_IOS.xcframework"
  spec.libraries = "c++", "iconv", "bz2", "z"
  spec.pod_target_xcconfig = { 'VALID_ARCHS' => 'armv7 arm64', 'VALID_ARCHS[sdk=iphonesimulator*]' => '' }

  spec.requires_arc = true
end
