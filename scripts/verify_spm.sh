#!/bin/bash
set -uo pipefail

# 校验 SPM 发布物料是否可用（发版前 / 发版后都能跑）
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

ZIP_PATH="dist/RTCSDK_IOS.xcframework.zip"
FAIL=0

fail() { echo "  ✗ $*"; FAIL=1; }
ok()   { echo "  ✓ $*"; }

echo "1) Package.swift"
if [ -f Package.swift ]; then
  ok "存在"
  MANIFEST_VERSION="$(sed -nE 's#.*download/([^/]+)/RTCSDK_IOS\.xcframework\.zip.*#\1#p' Package.swift | head -1)"
  MANIFEST_CHECKSUM="$(sed -nE 's#.*checksum: "([^"]*)".*#\1#p' Package.swift | head -1)"
  BIN_VERSION="$(plutil -extract CFBundleShortVersionString raw -o - Framework/RTCSDK_IOS.xcframework/ios-arm64/RTCSDK_IOS.framework/Info.plist 2>/dev/null)"
  [ "$MANIFEST_VERSION" = "$BIN_VERSION" ] && ok "版本号与 xcframework 一致：$BIN_VERSION" || fail "Package.swift 版本 $MANIFEST_VERSION ≠ xcframework $BIN_VERSION"
  echo "     release 下载地址：.../releases/download/$MANIFEST_VERSION/RTCSDK_IOS.xcframework.zip"
else
  fail "缺少 Package.swift"
  exit 1
fi

echo "2) 发布包 $ZIP_PATH"
if [ -f "$ZIP_PATH" ]; then
  ok "存在（$(du -h "$ZIP_PATH" | cut -f1 | tr -d ' ')）"
  CHECKSUM="$(swift package compute-checksum "$ZIP_PATH")"
  [ "$CHECKSUM" = "$MANIFEST_CHECKSUM" ] && ok "checksum 与 Package.swift 一致" || fail "checksum 不一致：文件 $CHECKSUM / 清单 $MANIFEST_CHECKSUM"
  TOP_LEVEL="$(unzip -l "$ZIP_PATH" | awk 'NR>3 {print $4}' | grep -v '^$' | cut -d/ -f1 | sort -u | tr '\n' ' ')"
  [ "$TOP_LEVEL" = "RTCSDK_IOS.xcframework " ] && ok "zip 根层级只有 RTCSDK_IOS.xcframework" || fail "zip 根层级异常：$TOP_LEVEL"
else
  fail "缺少 zip（先跑 scripts/make_spm_release.sh）"
fi

echo "3) XCFramework 切片"
INFO="Framework/RTCSDK_IOS.xcframework/Info.plist"
if [ -f "$INFO" ]; then
  LIBS="$(plutil -extract AvailableLibraries json -o - "$INFO" 2>/dev/null | python3 -c "
import json,sys
for lib in json.load(sys.stdin):
    variant = lib.get('SupportedPlatformVariant','')
    print(lib['LibraryIdentifier'] + ' -> ' + ','.join(lib['SupportedArchitectures']) + (' (' + variant + ')' if variant else ''))
")"
  echo "$LIBS" | sed 's/^/     /'
  echo "$LIBS" | grep -q '^ios-arm64 ' && ok "真机 arm64" || fail "缺少真机 arm64 切片"
  if echo "$LIBS" | grep -q 'ios-arm64-simulator\|ios-arm64_x86_64-simulator'; then
    ok "Apple Silicon 模拟器 arm64"
  else
    fail "缺少模拟器 arm64 切片：Apple Silicon 上无法在模拟器编译（Rosetta 方案在新 Xcode 已不可用），务必重新构建 xcframework 时补上"
  fi
else
  fail "缺少 xcframework Info.plist"
fi

echo "4) 真机二进制属性"
BIN="Framework/RTCSDK_IOS.xcframework/ios-arm64/RTCSDK_IOS.framework/RTCSDK_IOS"
if [ -f "$BIN" ]; then
  file "$BIN" | grep -q "dynamically linked shared library" && ok "动态库（SPM 会自动 Embed & Sign）" || echo "  ! 非动态库，需确认静态链接配置"
  otool -D "$BIN" | tail -1 | grep -q '@rpath/RTCSDK_IOS.framework/RTCSDK_IOS' && ok "install name 为 @rpath（可嵌入）" || fail "install name 不是 @rpath 形式"
  echo "     最低系统版本：$(vtool -show-build "$BIN" 2>/dev/null | grep -A2 LC_VERSION_MIN_IPHONEOS | grep -w version | awk '{print $2}')"

  [ -f "Framework/RTCSDK_IOS.xcframework/ios-arm64/RTCSDK_IOS.framework/Modules/module.modulemap" ] && ok "含 module.modulemap（Swift 可直接 import RTCSDK_IOS）" || fail "缺少 module.modulemap"
  [ -f "Framework/RTCSDK_IOS.xcframework/ios-arm64/RTCSDK_IOS.framework/PrivacyInfo.xcprivacy" ] && ok "含 PrivacyInfo.xcprivacy" || echo "  ! 无隐私清单"
fi

echo
[ "$FAIL" -eq 0 ] && echo "全部检查通过" || echo "存在未通过项，请先修复再发版"
exit "$FAIL"
