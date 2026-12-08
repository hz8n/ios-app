#!/usr/bin/env bash
# ROBOT IT — بناء IPA على macOS
# الاستخدام:
#   ./BUILD_IPA_ON_MAC.sh            ← IPA غير موقّع (لا يحتاج حساب Apple)
#   ./BUILD_IPA_ON_MAC.sh signed     ← IPA موقّع (يتطلب Team وحساب مطوّر)
set -euo pipefail

if [[ "$(uname)" != "Darwin" ]]; then
  echo "خطأ: هذا السكربت يعمل على macOS فقط، لأن بناء iOS يحتاج Xcode."
  exit 1
fi

cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  echo "خطأ: Flutter غير موجود في PATH."
  echo "ثبّته من: https://docs.flutter.dev/get-started/install/macos"
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "خطأ: Xcode غير مثبت."
  echo "ثبّته من App Store ثم نفّذ:"
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  echo "  sudo xcodebuild -license accept"
  exit 1
fi

if ! command -v pod >/dev/null 2>&1; then
  echo "تنبيه: CocoaPods غير مثبت، وسيحتاجه البناء."
  echo "ثبّته بالأمر: sudo gem install cocoapods"
  echo "أو: brew install cocoapods"
  echo
fi

echo "==> flutter pub get"
flutter pub get

MODE="${1:-unsigned}"

if [[ "$MODE" == "signed" ]]; then
  echo "==> بناء IPA موقّع (يتطلب اختيار Team في Xcode)"
  flutter build ipa --release
  echo
  echo "✅ الناتج في: build/ios/ipa/"
  echo "   ارفعه إلى TestFlight أو وزّعه Ad Hoc."
  exit 0
fi

echo "==> بناء iOS بدون توقيع"
flutter build ios --release --no-codesign

APP="build/ios/iphoneos/Runner.app"
if [[ ! -d "$APP" ]]; then
  echo "خطأ: لم يتم العثور على $APP"
  exit 1
fi

OUT_DIR="build/ios/ipa"
rm -rf "$OUT_DIR/Payload"
mkdir -p "$OUT_DIR/Payload"
cp -R "$APP" "$OUT_DIR/Payload/"

(
  cd "$OUT_DIR"
  rm -f ROBOT-IT-unsigned.ipa
  zip -qry ROBOT-IT-unsigned.ipa Payload
)

echo
echo "✅ تم إنشاء الملف:"
echo "   $(pwd)/build/ios/ipa/ROBOT-IT-unsigned.ipa"
echo
echo "هذا الملف غير موقّع. لتثبيته على iPhone:"
echo "  1) انقله إلى Windows أو Mac عليه Sideloadly."
echo "  2) وصّل iPhone ووثّق الجهاز."
echo "  3) اسحب IPA إلى Sideloadly ووقّعه بحساب Apple."
echo
echo "لبناء نسخة موقّعة بدل ذلك: ./BUILD_IPA_ON_MAC.sh signed"
