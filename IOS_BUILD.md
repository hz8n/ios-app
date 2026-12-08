# بناء وتثبيت نسخة iPhone (iOS)

> **للبناء السحابي من Linux عبر Codemagic، راجع [IOS_BUILD_GUIDE.md](IOS_BUILD_GUIDE.md).**
> هذا الملف يشرح البناء المحلي على جهاز Mac.

مشروع iOS كامل وجاهز داخل `ios/`، لكن **بناء ملف IPA أو .app يتطلب macOS مع Xcode**؛
لا يمكن إنتاجه على خادم Linux الحالي لأن تجميع iOS يعتمد على أدوات Apple المغلقة.
هذا الملف يشرح الطريق الأقصر للحصول على ملف تثبيت iPhone.

---

## 1) المتطلبات

- جهاز Mac (macOS 14 Sonoma أو أحدث مُفضّل).
- **Xcode 16+** من App Store، ثم:
  ```bash
  sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
  sudo xcodebuild -runFirstLaunch
  ```
- Flutter 3.50.2 (أو أحدث stable):
  ```bash
  git clone https://github.com/flutter/flutter.git -b stable ~/flutter
  export PATH="$HOME/flutter/bin:$PATH"
  flutter doctor
  ```
- CocoaPods (غالبًا يكفي `sudo gem install cocoapods` أو Homebrew).
- حساب Apple:
  - **مجاني**: تثبيت على جهازك فقط، وصلاحية التطبيق 7 أيام.
  - **Apple Developer Program (99$/سنة)**: TestFlight وتوزيع Ad Hoc وApp Store.

---

## 2) نقل المشروع إلى الـ Mac

انسخ مجلد المشروع كاملًا (بدون مجلد `build/` لتسريع النقل):

```bash
# من جهاز Linux إلى الـ Mac (مثال)
rsync -av --exclude build --exclude .dart_tool \
  /home/whoami/robot_it_flutter/ user@mac.local:~/robot_it_flutter/
```

أو استخدم Git/Archivo/ZIP. ثم على الـ Mac:

```bash
cd ~/robot_it_flutter
flutter pub get
```

> في Flutter 3.50 قد يعمل المشروع بنظام Swift Package Manager تلقائيًا.
> إن أنشأ Flutter ملف `ios/Podfile` أثناء البناء، فشغّل `cd ios && pod install` مرة واحدة.

---

## 2.1) الطريق الأسرع: IPA غير موقّع (بدون حساب Apple)

إذا كان الهدف مجرد الحصول على ملف IPA لتوقيعه لاحقًا بـ Sideloadly أو AltStore،
فلا تحتاج حساب Apple Developer. على الـ Mac:

```bash
./BUILD_IPA_ON_MAC.sh
```

السكربت يثبّت الحزم، يبني iOS بدون توقيع، ويُنشئ:

```text
build/ios/ipa/ROBOT-IT-unsigned.ipa
```

هذا الملف لا يُثبّت مباشرة على iPhone؛ وقّعه بحساب Apple مجاني عبر Sideloadly
(صلاحية 7 أيام) أو بحساب مطوّر مدفوع (سنة كاملة/TestFlight).
التفاصيل في `SIGN_AND_INSTALL_AR.txt`.

---

## 3) ضبط التوقيع في Xcode

1. افتح:
   ```bash
   open ios/Runner.xcworkspace
   ```
   (استخدم `.xcworkspace` وليس `.xcodeproj`).
2. اختر Target **Runner** → تبويب **Signing & Capabilities**.
3. فعّل **Automatically manage signing**.
4. اختر **Team** الخاص بك.
5. غيّر **Bundle Identifier** إن رغبت. القيمة الحالية:
   ```
   com.robotit.robotit
   ```
   يجب أن يكون فريدًا داخل حسابك؛ مثلًا `com.yourname.robotit`.
6. تأكد من **Deployment Target**: iOS 15.0.
7. اسم التطبيق الظاهر: **ROBOT IT**، والأيقونات مولّدة من شعار الاستوديو.

---

## 4) تجربة سريعة على المحاكي

```bash
open -a Simulator
flutter devices
flutter run -d ios
```

## 5) تثبيت على iPhone حقيقي (حساب مجاني)

1. وصّل الـ iPhone بالـ Mac واختر **Trust**.
2. في Xcode اختر جهازك من قائمة الأجهزة أعلى النافذة.
3. اضغط Run (▶). أول مرة:
   - iPhone: الإعدادات → عام → VPN وإدارة الجهاز → ائتمان المطور.
   - إن ظهرت رسالة «Untrusted Developer» اتبع نفس المسار.
4. التطبيق يعمل 7 أيام ثم تحتاج إعادة التثبيت (قيد الحساب المجاني).

---

## 6) إنتاج IPA للتوزيع/TestFlight

### الطريقة الموصى بها: Xcode Organizer
```bash
flutter build ipa --release
```
الناتج:
```
build/ios/ipa/robot_it.ipa
build/ios/archive/Runner.xcarchive
```
ثم:
```bash
open build/ios/archive/Runner.xcarchive
```
أو `open ios/Runner.xcworkspace` → Product → Archive → Distribute App، واختر:
- **App Store Connect / TestFlight**، أو
- **Ad Hoc** لتثبيت مباشر على أجهزة محددة، أو
- **Development**.

### رفع TestFlight
1. أنشئ التطبيق في [App Store Connect](https://appstoreconnect.apple.com) بنفس Bundle ID.
2. من Xcode Organizer اختر **Distribute App → App Store Connect → Upload**.
3. بعد المعالجة، أضف المختبِرين من TestFlight.
4. ثبّت تطبيق **TestFlight** على iPhone وقبل الدعوة.

### تصدير IPA موقّع يدويًا
```bash
flutter build ipa --release \
  --export-method ad-hoc \
  --export-options-plist=ios/ExportOptions.plist
```
أنشئ `ExportOptions.plist` بحسب Team ID وطريقة التوزيع، أو استخدم واجهة Xcode التي تولّده تلقائيًا.

---

## 7) ماذا يوجد جاهزًا في المشروع؟

- `ios/Runner.xcworkspace` و`Runner.xcodeproj` كاملان.
- `CFBundleDisplayName = ROBOT IT`.
- Bundle ID: `com.robotit.robotit`.
- أيقونات AppIcon بكل المقاسات (من `assets/images/logo.jpg`).
- دعم RTL واللغتين، وكل الشاشات تعمل على iOS.
- لا توجد صلاحيات حساسة مطلوبة حاليًا، لذا لن تحتاج تعديل `Info.plist` لإشعارات
  الكاميرا/الموقع. عند إضافة Firebase Cloud Messaging لاحقًا أضف
  `Push Notifications` capability.

---

## 8) حل المشاكل الشائعة

| المشكلة | الحل |
|---|---|
| `CocoaPods not installed` | `sudo gem install cocoapods && pod setup` |
| `No signing certificate` | سجّل الدخول بحساب Apple في Xcode → Settings → Accounts |
| `Bundle identifier already in use` | غيّر Bundle ID إلى قيمة فريدة |
| `Runner.xcodeproj` لا يعرض الحزم | افتح `Runner.xcworkspace` |
| فشل بعد تحديث Flutter | `flutter clean && flutter pub get && cd ios && pod install` |
| تطبيق يختفي بعد 7 أيام | طبيعي للحساب المجاني؛ استخدم حساب مطوّر مدفوع |

---

## 9) الخلاصة

- **Android**: ملف APK جاهز الآن في `release/ROBOT-IT-android-v1.0.0.apk`.
- **iOS**: المشروع جاهز 100%، والخطوة الوحيدة المتبقية هي فتحه على macOS/Xcode
  وتوقيعه بحساب Apple لإخراج IPA أو نشره على TestFlight.
