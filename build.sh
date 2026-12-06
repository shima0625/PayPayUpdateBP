#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
: "${SDKROOT:?SDKROOT縺ｫiPhoneOS SDK縺ｮ繝代せ繧呈欠螳壹＠縺ｦ縺上□縺輔＞}"
CC="${CC:-clang}"
LDID="${LDID:-ldid}"
mkdir -p build
"$CC" -target arm64-apple-ios15.0 -isysroot "$SDKROOT" -dynamiclib -fno-objc-arc -O2 -framework Foundation -framework CFNetwork -lobjc PayPayVersionCompat.m -o build/PayPayVersionCompat.dylib
"$LDID" -S build/PayPayVersionCompat.dylib
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
chmod 755 "$stage"
mkdir -p "$stage/DEBIAN" "$stage/var/jb/usr/lib/TweakInject"
cp control "$stage/DEBIAN/control"
install -m 755 build/PayPayVersionCompat.dylib "$stage/var/jb/usr/lib/TweakInject/PayPayVersionCompat.dylib"
install -m 644 PayPayVersionCompat.plist "$stage/var/jb/usr/lib/TweakInject/PayPayVersionCompat.plist"
dpkg-deb --root-owner-group -Zgzip --build "$stage" build/jp.shima.paypayupdatebp_0.1.0_iphoneos-arm64.deb
