# ROBOT IT — تطبيق Flutter متعدد المنصات

تطبيق عربي أولًا (RTL) بواجهة إنجليزية اختيارية، مبني بـ **Flutter/Dart**، يعيد تقديم هوية
ROBOT IT البنفسجية/المرصودة بتصميم أكثر فخامة وحيوية. التطبيق يعمل على **Android** و**iPhone**
و**الويب**، وجميع المحتوى والتفاعلات تعمل الآن ببيانات تجريبية قابلة للتعديل، مع تجهيز واضح
لربط Firebase لاحقًا.

> **المطور / Programmer:** Al3rab

---

## 1) ما الذي تم تنفيذه؟

### الواجهة العامة
- شاشة افتتاحية متحركة بهوية ROBOT IT واسم المطور.
- الرئيسية: هيرو تفاعلي، إحصائيات متحركة، خدمات مميزة، أعمال مختارة، أخبار، مسابقات، وآراء عملاء.
- استكشف: الأقسام (البرمجة والتطوير/Raghad، التصميم/Malak، التسويق/Nizar)، الخدمات، الأعمال،
  الفريق، الأسئلة الشائعة، والأخبار مع فلاتر وبحث داخلي.
- صفحة قسم مستقلة لكل قسم مع أعضائه وخدماته وأعماله.
- الخدمات والأعمال: بطاقات، تفاصيل، مفضلة، ومشاركة/نسخ.
- الفريق: ملفات الأعضاء، المهارات، وشارة قائد القسم.
- الموقع الرسمي: معاينة داخل التطبيق، فتح الرابط، نسخه، وروابط التواصل الاجتماعي.
- البحث الشامل: خدمات، أعمال، فريق، أخبار، وأسئلة شائعة مع اقتراحات وفلاتر.
- الإشعارات: تصنيفات، غير مقروء، تعليم الكل كمقروء، وتفاصيل كل إشعار.
- الوضع الداكن/الفاتح/النظام، تكبير الخط، التباين العالي، وتقليل الحركة.

### تجربة العميل
- نموذج طلب خدمة كامل: نوع الخدمة، الوصف، المتطلبات، مدة التنفيذ، طريقة التواصل،
  كوبون خصم، ورفع اسم مرفق (بيانات تجريبية).
- التحقق من الكوبونات وحساب السعر النهائي والخصم.
- متابعة الطلبات عبر رمز تتبع، حالات (جديد/مراجعة/عرض سعر/قيد التنفيذ/مكتمل/مرفوض).
- قبول عرض السعر أو رفضه أو طلب تعديل، إكمال الطلب، وتقييم الخدمة بالنجوم والتعليق.
- المسابقات: مسابقات رسمية وتدريبية، أسئلة مؤقتة، نتائج فورية، لوحة صدارة،
  نقاط، وشارات، وكوبونات تُمنح عند الفوز.
- الحساب: الملف الشخصي، الإحصائيات، المفضلة، الكوبونات، الإعدادات، تسجيل الخروج،
  وتبديل الشخصيات التجريبية.

### مساحة العمل والإدارة
- Workspace: مشاريع الفريق، تقدم المشاريع، المهام، تغيير حالة المهمة، إضافة مهمة،
  ملفات ومرفقات، وسجل النشاط.
- Admin: لوحة مؤشرات، رسم أسبوعي، إدارة الخدمات (إضافة/تعديل/حذف)، الأعمال،
  الأخبار، الكوبونات، المستخدمين والأدوار، مراجعة التقييمات، وإرسال إشعارات.
- صلاحيات حسب الدور: GUEST / CLIENT / TEAM_MEMBER / DEPT_LEAD / ADMIN.
- كل التعديلات تُحفظ محليًا عبر `shared_preferences` وتبقى بعد إعادة التشغيل.

### الشخصيات التجريبية
من شاشة الحساب → أيقونة تبديل الحساب، أو من قائمة التطبيق:
زائر، عميل، عضو فريق، قائد قسم، ومدير. الحساب الافتراضي: **عميل**.

---

## 2) التقنيات

| العنصر | الاختيار |
|---|---|
| الإطار | Flutter 3.50.2 / Dart 3.14.2 |
| إدارة الحالة | `provider` + `AppStore` واحد |
| التخزين المحلي | `shared_preferences` |
| الروابط الخارجية | `url_launcher` |
| الخطوط | Cairo (عربي) + Space Grotesk (لاتيني) |
| الأيقونات | Material + Cupertino |
| الاتجاه | RTL افتراضي، LTR عند الإنجليزية |
| المنصات | Android (minSdk 24، targetSdk 36) · iOS 15+ · Web |

> ملاحظة: Flutter 3.50 يفصل حزم المنصات، لذلك تستخدم الشاشات
> `package:material_ui/material_ui.dart` و`package:cupertino_ui/cupertino_ui.dart`.

---

## 3) هيكل المشروع

```
lib/
├── app.dart                     # MaterialApp والثيمات واللغات
├── main.dart                    # التهيئة وProvider
├── core/
│   ├── localization/l10n.dart   # كل نصوص AR/EN
│   ├── theme/                   # الألوان والثيم الفاخر
│   ├── utils/                   # أدوات عامة واستجابة الشاشات
│   └── widgets/                 # GlassCard، الأزرار، الأفاتار، الخلفية...
├── data/
│   ├── models.dart              # نماذج البيانات وcopyWith
│   └── demo_data.dart           # كل البيانات التجريبية التفاعلية
├── state/app_store.dart         # الحالة والإجراءات والحفظ المحلي
└── features/
    ├── splash/                  # شاشة الافتتاح
    ├── shell/                   # التنقل السفلي/الجانبي
    ├── home/ explore/           # الرئيسية والاستكشاف والأقسام
    ├── competitions/            # المسابقات والاختبار
    ├── requests/                # الطلبات والتفاصيل والتقييم
    ├── workspace/               # مساحة عمل الفريق
    ├── admin/                   # لوحة الإدارة
    ├── account/                 # الحساب والإعدادات
    └── common/                  # البحث، الإشعارات، الموقع، القوائم، البطاقات
```

---

## 4) التشغيل والتطوير

```bash
cd /home/whoami/robot_it_flutter
/home/whoami/flutter/bin/flutter pub get
/home/whoami/flutter/bin/flutter run          # جهاز/محاكي متصل
/home/whoami/flutter/bin/flutter analyze      # يجب أن ينتهي بـ No issues found
/home/whoami/flutter/bin/flutter test         # اختبار الدخان
```

### بناء Android

```bash
export ANDROID_HOME=/home/whoami/Android/Sdk
/home/whoami/flutter/bin/flutter build apk --release
# الناتج: build/app/outputs/flutter-apk/app-release.apk
```

### بناء الويب

```bash
/home/whoami/flutter/bin/flutter build web --release
# الناتج: build/web
```

### بناء iOS

يتطلب macOS + Xcode للبناء المحلي. راجع **[IOS_BUILD.md](IOS_BUILD.md)** للخطوات الكاملة.

للبناء السحابي من Arch Linux عبر Codemagic وإخراج IPA موقّع، راجع
**[IOS_BUILD_GUIDE.md](IOS_BUILD_GUIDE.md)** وملف **[codemagic.yaml](codemagic.yaml)**.

---

## 5) ملفات التسليم الجاهزة

| الملف | الحجم | الوصف |
|---|---|---|
| [`release/ROBOT-IT-android-v1.0.0.apk`](release/ROBOT-IT-android-v1.0.0.apk) | ~54 MB | نسخة Android كاملة قابلة للتثبيت |
| [`release/ROBOT-IT-web-v1.0.0.zip`](release/ROBOT-IT-web-v1.0.0.zip) | ~15 MB | نسخة ويب جاهزة للاستضافة |
| [`release/ROBOT-IT-source-v1.0.0.zip`](release/ROBOT-IT-source-v1.0.0.zip) | ~3.3 MB | المشروع الكامل (Flutter + iOS) للبناء على Mac |

- حزمة Android: `com.robotit.robot_it` · الإصدار `1.0.0 (1)`.
- APK موقّع حاليًا بمفتاح debug الافتراضي ليُثبّت مباشرة. للنشر على Google Play
  أنشئ keystore خاصًا وفعّل `signingConfig` في `android/app/build.gradle.kts`
  (التفاصيل في قسم النشر أدناه).
- بصمات SHA-256:

```
b0822868bf828171f607e5d5f9871352089ce9468609e83027cac35d471d364b  ROBOT-IT-android-v1.0.0.apk
bc37fb11a80a0aaaf1bcd1056859ac0482a8e6fa5c6ef7f86496797a59124139  ROBOT-IT-web-v1.0.0.zip
dc4487c1e547c9db0ebee82a492882ef6bea7a87e738287985c9f4d887ed9a3e  ROBOT-IT-source-v1.0.0.zip
```

### تثبيت APK على Android
1. انقل الملف إلى الهاتف أو نزّله عليه.
2. اسمح بـ «تثبيت التطبيقات من مصادر غير معروفة» لمدير الملفات/المتصفح.
3. افتح الملف → تثبيت → تشغيل **ROBOT IT**.

> إن ظهر تحذير Play Protect بسبب التوقيع التجريبي، اختر «تثبيت على أي حال».
> هذا طبيعي للتطبيقات غير المنشورة على المتجر.

---

## 6) النشر على Google Play (اختياري)

1. أنشئ keystore:
   ```bash
   keytool -genkey -v -keystore ~/robot-it-release.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias robotit
   ```
2. أنشئ `android/key.properties`:
   ```properties
   storePassword=...
   keyPassword=...
   keyAlias=robotit
   storeFile=/home/whoami/robot-it-release.jks
   ```
3. اربط التوقيع في `android/app/build.gradle.kts` ثم:
   ```bash
   flutter build appbundle --release
   ```
4. ارفع `build/app/outputs/bundle/release/app-release.aab` إلى Play Console.

---

## 7) Firebase لاحقًا

التطبيق حاليًا Demo-first بالكامل. مخطط الربط، ومطابقة النماذج بالمجموعات، وخطوات
الترحيل موجودة في **[FIREBASE_INTEGRATION.md](FIREBASE_INTEGRATION.md)**، مع نسخة من
قواعد Firestore والمخطط في مجلد `firebase/`.

---

## 8) الاختبارات والجودة

- `flutter analyze` → **No issues found**.
- `flutter test` → اختبار دخان ناجح (شاشة الافتتاح، الهوية، واسم المطور).
- اختبار يدوي: تبديل اللغات، الثيمات، الأدوار، إنشاء طلب، كوبون، مسابقة، مهمة،
  إشعار، وتعديلات الإدارة.

---

## 9) ملاحظات وحدود معروفة

- iOS: لا يمكن إنتاج IPA على هذا المضيف (Linux). المشروع الكامل لـ iOS جاهز في `ios/`،
  ويلزم بناء لاحق على macOS/Xcode. التفاصيل في `IOS_BUILD.md`.
- البيانات تجريبية ومحلية وليست مشتركة بين الأجهزة حتى يتم ربط Firebase.
- رفع الملفات في نموذج الطلب يسجل اسم الملف فقط (بدون تخزين سحابي) في الوضع التجريبي.
- الإشعارات داخل التطبيق فقط؛ إشعارات الدفع تحتاج Firebase Cloud Messaging.

---

## 10) الشكر

- **Al3rab** — البرمجة وتطوير التطبيق.
- فريق ROBOT IT — المحتوى والهوية والتصميم.
- Flutter & المجتمع مفتوح المصدر.

© 2026 ROBOT IT. جميع الحقوق محفوظة.
