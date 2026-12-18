#!/bin/sh
# 配布用の Blankey.zip を作る
#
# Developer ID Application 証明書がある場合:
#   ビルド → 署名 → 公証 → 公証結果の添付 → zip
# 証明書がない場合（または --unsigned を付けた場合）:
#   ビルド → アドホック署名 → zip（公証なし。初回起動時に Gatekeeper の警告が出る）
#
# 署名・公証する場合の事前準備（1回だけ）
#   1. Developer ID Application 証明書をキーチェーンに入れる
#   2. 公証用の認証情報を保存する:
#        xcrun notarytool store-credentials "blankey-notary"
#
# 使い方
#   ./release.sh              証明書があれば署名・公証、なければ署名なし
#   ./release.sh --unsigned   証明書があっても署名なしで作る
#   環境変数で上書きできる:
#     SIGN_IDENTITY   署名に使う証明書（省略時はキーチェーンから自動で探す）
#     NOTARY_PROFILE  公証用の認証情報の名前（省略時は blankey-notary）
set -e
cd "$(dirname "$0")"

APP=Blankey.app
DIST=dist
ZIP="$DIST/Blankey.zip"
NOTARY_PROFILE="${NOTARY_PROFILE:-blankey-notary}"

UNSIGNED=0
[ "$1" = "--unsigned" ] && UNSIGNED=1

if [ "$UNSIGNED" = 0 ] && [ -z "$SIGN_IDENTITY" ]; then
  SIGN_IDENTITY=$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -1)
  [ -z "$SIGN_IDENTITY" ] && UNSIGNED=1
fi

./build.sh
# Finder などが付ける拡張属性を消す（zip に ._ ファイルが混ざるのと、署名エラーを防ぐ）
xattr -cr "$APP"
mkdir -p "$DIST"
rm -f "$ZIP"

if [ "$UNSIGNED" = 1 ]; then
  echo "Developer ID 証明書を使わずに作ります（公証なし）。"
  # Apple シリコンでは署名のないアプリは起動できないため、アドホック署名だけ付ける
  codesign --force --sign - "$APP"
  codesign --verify --strict "$APP"
  ditto -c -k --norsrc --noextattr --keepParent "$APP" "$ZIP"
  echo "完成（署名なし）: $(pwd)/$ZIP ($(du -h "$ZIP" | cut -f1))"
  exit 0
fi

echo "署名に使う証明書: $SIGN_IDENTITY"

echo "署名しています..."
codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
codesign --verify --strict --verbose=2 "$APP"

ditto -c -k --norsrc --noextattr --keepParent "$APP" "$ZIP"

echo "公証に送っています（数分かかります）..."
xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait

echo "公証の結果をアプリに添付しています..."
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"

# 添付後のアプリで zip を作り直す
rm -f "$ZIP"
ditto -c -k --norsrc --noextattr --keepParent "$APP" "$ZIP"

echo "Gatekeeper の判定:"
spctl --assess --type execute --verbose=2 "$APP"

echo "完成: $(pwd)/$ZIP ($(du -h "$ZIP" | cut -f1))"
