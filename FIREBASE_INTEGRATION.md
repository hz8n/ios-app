# ربط Firebase — دليل التكامل

النسخة الحالية **Demo-first**: كل البيانات في `lib/data/demo_data.dart`، وكل التفاعلات
تُحفظ محليًا عبر `shared_preferences` داخل `lib/state/app_store.dart`. هذا مقصود حتى
يكون التطبيق قابلًا للتجربة الكاملة قبل أي إعداد سحابي.

عند جاهزيتك، اتبع هذا الدليل لتحويل `AppStore` إلى طبقة تعمل مع Firestore/Auth/Storage
مع الحفاظ على نفس واجهات الشاشات ونفس تجربة الاستخدام.

---

## 1) ما الموجود مسبقًا؟

- مخطط البيانات الكامل: `firebase/firebase-blueprint.json`
- قواعد Firestore المستخرجة من مشروع ROBOT IT السابق: `firebase/firestore.rules`
- عنوان الموقع الرسمي داخل `DemoData.websiteUrl`.
- بنية النماذج: `lib/data/models.dart` (كل الكيانات و`copyWith`).

> القواعد والمخطط منقولان من المشروع السابق للمراجعة والانطلاق، وليستا إعدادًا نهائيًا.
> راجعهما جيدًا قبل `deploy`، خصوصًا صلاحيات الكتابة والإدارة.

---

## 2) إنشاء/ربط مشروع Firebase

```bash
# ثبّت FlutterFire CLI مرة واحدة
dart pub global activate flutterfire_cli

cd /home/whoami/robot_it_flutter
flutterfire configure
```

- اختر مشروع Firebase (أو أنشئ واحدًا باسم `robot-it`).
- اختر المنصات: **android** و**ios** و**web**.
- سيولّد `lib/firebase_options.dart` ويضيف ملفات المنصات المطلوبة
  (`android/app/google-services.json`، وإعدادات iOS في Xcode).

ثم أضف الحزم:

```bash
flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage \
  firebase_messaging firebase_app_check
```

على macOS/iOS شغّل لاحقًا:
```bash
cd ios && pod install
```
إن كان المشروع يستخدم Swift Package Manager فسيتكفل Flutter بذلك.

---

## 3) التهيئة في `main.dart`

الوضع الحالي:
```dart
WidgetsFlutterBinding.ensureInitialized();
final prefs = await SharedPreferences.getInstance();
runApp(ChangeNotifierProvider(
  create: (_) => AppStore(prefs),
  child: const RobotItApp(),
));
```

المطلوب:
```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
// اختياري لكنه مهم للإنتاج
await FirebaseAppCheck.instance.activate();
final prefs = await SharedPreferences.getInstance();
runApp(ChangeNotifierProvider(
  create: (_) => AppStore(prefs),
  child: const RobotItApp(),
));
```

---

## 4) خريطة النماذج إلى مجموعات Firestore

| النموذج في Dart | المجموعة | ملاحظات |
|---|---|---|
| `Department` | `departments` | أقسام الاستوديو وترتيبها |
| `TeamMember` | `team_members` | أعضاء الفريق وقادة الأقسام |
| `Service` | `services` | الخدمات، السعر، المدة، الترتيب |
| `PortfolioProject` | `portfolio_projects` | الأعمال والمعرض |
| `NewsItem` | `announcements` | الأخبار/الإعلانات |
| `FaqItem` | `faqs` | الأسئلة الشائعة |
| `Quiz` + `Question` | `competitions` + `competitions/{id}/questions` | كل مسابقة وأسئلتها |
| `LeaderboardEntry` | `game_results` + `user_points` | نتائج المحاولات والنقاط |
| `ServiceRequest` | `service_requests` | الطلبات، العرض، الحالة، الكوبون، التقييم |
| `WorkspaceTask` | `tasks` | مهام الفريق والحالة والأولوية |
| `WorkspaceProject` | `workspace_projects` | مشاريع العمل الداخلية وتقدمها |
| `ManagedFile` | `files` | الملفات وبياناتها |
| `ActivityLog` | `activity_logs` | سجل النشاط |
| `Coupon` | `coupons` | الكوبونات وصلاحيتها |
| `AppNotification` | `notifications` | إشعارات المستخدم |
| `Review` | `reviews` | تقييمات الخدمات ومراجعتها |
| `UserRecord` / `UserProfile` | `users` + `admins` | الملف والدور والسجل الإداري |
| `SocialLink` | `social_links` | روابط التواصل |
| إعدادات الموقع | `website_settings` | نصوص/روابط الموقع |

نماذج مساعدة: `ServiceReview` = `reviews`، `AdminRegistry` = `admins`،
`ManagedFile` = `files`، `GameResult` = `game_results`.

---

## 5) ترحيل `AppStore` على مراحل

الهدف: لا تستدعي الشاشات Firestore مباشرة. تبقى الشاشات تقرأ من `AppStore`،
ويتحول `AppStore` تدريجيًا إلى واجهة فوق Repositories.

### المرحلة 1 — الكتالوج للقراءة فقط
- أنشئ `CatalogRepository` يجلب `services`, `portfolio_projects`, `team_members`,
  `departments`, `announcements`, `faqs`, `competitions`.
- استخدم `StreamSubscription` أو `StreamBuilder` واحدًا في `AppStore`.
- أبقِ `DemoData` كبيانات احتياطية عند فشل الشبكة/عدم التهيئة.

### المرحلة 2 — العميل
- `submitRequest` → `add` إلى `service_requests` مع:
  `userId`, `trackingCode`, `status: pending`, `createdAt: FieldValue.serverTimestamp()`.
- `validateCoupon` → قراءة `coupons` والتحقق من `expiresAt`, `serviceIds`, `isActive`.
- التقييم → `reviews` ثم تحديث `service_requests/{id}.review`.
- الإشعارات → `notifications` مفلترة بـ `userId` (أو عامة `audience == 'all'`).

### المرحلة 3 — مساحة العمل والإدارة
- المهام: `tasks` مع `updateTaskStatus` و`addTask`.
- المشاريع: `workspace_projects` مع تحديث التقدم.
- الملفات: ارفع إلى Storage ثم احفظ `downloadUrl` في `files`.
- الإدارة: `saveService`, `savePortfolio`, `saveNews`, `saveCoupon`,
  `updateUserRole`, `moderateReview`, `sendNotification`.

### المرحلة 4 — المصادقة والأدوار
- `FirebaseAuth`:
  - زائر → تسجيل دخول مجهول اختياري.
  - عميل/عضو → بريد وكلمة مرور أو Google.
- الدور الحقيقي يُقرأ من `users/{uid}.role` و`admins/{uid}`، ولا يُعتمد أبدًا
  على قيمة يرسلها العميل.
- استخدم Custom Claims للأدوار الحساسة إن أمكن، مع تحديثها من Cloud Function.

### المرحلة 5 — الدفع والإشعارات
- تفعيل الثيمات واللغة عبر `shared_preferences` كما هي (لا داعي للرفع).
- FCM: خزّن `fcmToken` داخل `users/{uid}`، وأرسل من Cloud Functions أو Admin SDK.
- Deep links للطلب/المسابقة/الإشعار عبر `go_router` أو `Navigator` مع `onGenerateRoute`.

---

## 6) مثال مستندات

### `services/{serviceId}`
```json
{
  "titleAr": "تصميم واجهات التطبيقات",
  "titleEn": "App UI/UX Design",
  "descriptionAr": "...",
  "descriptionEn": "...",
  "featuresAr": ["Figma", "Design System"],
  "featuresEn": ["Figma", "Design System"],
  "priceAmount": 1900,
  "priceCurrency": "SAR",
  "estimatedDurationAr": "14 يومًا",
  "estimatedDurationEn": "14 days",
  "departmentId": "design",
  "iconKey": "app_ui",
  "sortOrder": 2,
  "visibility": "public",
  "createdAt": "SERVER_TIMESTAMP",
  "updatedAt": "SERVER_TIMESTAMP"
}
```

### `service_requests/{requestId}`
```json
{
  "userId": "uid",
  "trackingCode": "REQ-2026-1042",
  "requesterName": "سارة العتيبي",
  "contactInfo": "sara@example.com",
  "requestKind": "service",
  "serviceId": "srv_app_ui",
  "description": "...",
  "requirements": "...",
  "couponCode": "WELCOME15",
  "discountAmount": 285,
  "quotedPrice": 1615,
  "status": "quoted",
  "createdAt": "SERVER_TIMESTAMP",
  "updatedAt": "SERVER_TIMESTAMP"
}
```

### `notifications/{notificationId}`
```json
{
  "userId": "uid",
  "titleAr": "تم استلام طلبك",
  "titleEn": "Request received",
  "bodyAr": "...",
  "bodyEn": "...",
  "category": "requests",
  "isRead": false,
  "createdAt": "SERVER_TIMESTAMP"
}
```

---

## 7) نشر القواعد

```bash
# من جذر المشروع بعد تثبيت Firebase CLI
firebase login
firebase use <project-id>
firebase deploy --only firestore:rules
```

ننصح أيضًا بـ:
- `firebase deploy --only storage` عند إضافة Storage Rules.
- مراجعة `firebase/firestore.rules` بندًا بندًا: من يقرأ؟ من يكتب؟ ما الحقول المسموح
  بتعديلها من العميل؟
- تفعيل **App Check** (Play Integrity / DeviceCheck) قبل الإنتاج.
- عدم السماح للعميل بتعديل `role`, `points`, `quotedPrice`, `finalPrice`, `status`
  إلا عبر مسارات إدارية موثوقة (Cloud Functions/Admin SDK).

---

## 8) Offline وسلوك الشبكة

- Firestore يتكشف عدم الاتصال ويحفظ الطلبات محليًا تلقائيًا على Android/iOS.
- أبقِ `AppStore` قادرًا على العمل بالبيانات التجريبية عند أول تشغيل أو فشل الجلب.
- استخدم `FieldValue.serverTimestamp()` وليس وقت الجهاز.
- أظهر حالات تحميل/خطأ/إعادة محاولة في الشاشات (البنية الحالية تدعم `EmptyState`).

---

## 9) قائمة تحقق قبل الإنتاج

- [ ] `flutterfire configure` لكل المنصات.
- [ ] `google-services.json` و`GoogleService-Info.plist` خارج Git إن كانت السياسة تمنع.
- [ ] تفعيل Auth وتسجيل الدخول.
- [ ] قراءة الكتالوج من Firestore مع Fallback.
- [ ] إنشاء الطلبات وتحديث حالتها.
- [ ] الكوبونات والنقاط عبر Transactions.
- [ ] رفع الملفات إلى Storage.
- [ ] قواعد أمان مُراجعة ومختبرة بـ Emulator.
- [ ] App Check + Crashlytics/Analytics اختياريًا.
- [ ] FCM + اختبار إشعار حقيقي على جهاز.
- [ ] نسخ احتياطي/تصدير للبيانات.

---

## 10) مراجع سريعة

- FlutterFire: <https://firebase.flutter.dev>
- Firestore Security Rules: <https://firebase.google.com/docs/firestore/security/get-started>
- App Check: <https://firebase.google.com/docs/app-check>
- FCM: <https://firebase.google.com/docs/cloud-messaging>
