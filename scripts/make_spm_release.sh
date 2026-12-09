#!/bin/bash
set -euo pipefail

# 生成 SPM 用的二进制包（zip + checksum），并同步到 Package.swift
# 用法：./scripts/make_spm_release.sh [版本号]
#   不传版本号时，取 xcframework 内 Info.plist 的 CFBundleShortVersionString
# 之后把 dist/RTCSDK_IOS.xcframework.zip 上传到 GitHub Release（tag = 版本号）

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

XCFRAMEWORK="Framework/RTCSDK_IOS.xcframework"
DIST_DIR="dist"
ZIP_PATH="$DIST_DIR/RTCSDK_IOS.xcframework.zip"

[ -d "$XCFRAMEWORK" ] || { echo "error: 找不到 $XCFRAMEWORK" >&2; exit 1; }

VERSION="${1:-}"
if [ -z "$VERSION" ]; then
  VERSION="$(plutil -extract CFBundleShortVersionString raw -o - \
    "$XCFRAMEWORK/ios-arm64/RTCSDK_IOS.framework/Info.plist" 2>/dev/null || true)"
fi
if [ -z "$VERSION" ]; then
  echo "error: 无法确定版本号，请作为第一个参数传入" >&2
  exit 1
fi
echo "==> 版本号：$VERSION"

[ -d "$XCFRAMEWORK" ] || { echo "error: 找不到 $XCFRAMEWORK" >&2; exit 1; }

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# zip 内必须是 .xcframework 目录在根层级，否则 SPM 校验失败
ditto "$XCFRAMEWORK" "$TMP_DIR/RTCSDK_IOS.xcframework"
find "$TMP_DIR" -name ".DS_Store" -delete
ditto -c -k --norsrc --keepParent "$TMP_DIR/RTCSDK_IOS.xcframework" "$ZIP_PATH"

echo "==> 已生成 $(du -h "$ZIP_PATH" | cut -f1 | tr -d " ") 的 $ZIP_PATH"

CHECKSUM="$(swift package compute-checksum "$ZIP_PATH")"
echo "==> checksum：$CHECKSUM"

# 同步版本号与 checksum 到 Package.swift
sed -i '' -E "s/^let version = \"[^\"]*\"/let version = \"$VERSION\"/" Package.swift
sed -i '' -E "s/^let checksum = \"[^\"]*\"/let checksum = \"$CHECKSUM\"/" Package.swift
echo "==> 已更新 Package.swift"

cat <<EOF

下一步：
1. 创建并推送 tag：   git tag ${VERSION} && git push origin ${VERSION}
   （若该 tag 已存在，说明这个版本早就发过、且不含 Package.swift。
     SPM 只认 tag 里那份 Package.swift，请把 podspec 升一个 patch 版本重新跑本脚本，
     不要去移动已经发布的 tag。）
2. 在 GitHub 上新建 Release（tag 选 ${VERSION}），把
   $ZIP_PATH
   作为附件上传，文件名保持不变：RTCSDK_IOS.xcframework.zip
3. 推送 Package.swift 修改：git add Package.swift && git commit -m "chore: SPM support ${VERSION}" && git push
4. 使用者刷新：File > Packages > Update to Latest Package Versions

校验方式（发布后执行）：
   swift package compute-checksum $ZIP_PATH   # 必须与 Package.swift 中一致
   curl -sIL https://github.com/crproject007/rtcsdk_ios_library/releases/download/${VERSION}/RTCSDK_IOS.xcframework.zip | head -1
EOF
