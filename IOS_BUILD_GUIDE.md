# ROBOT IT — iOS Build & Codemagic Guide

This guide prepares the existing **ROBOT IT** Flutter application for an iOS
build on Codemagic's macOS cloud machines while development continues on
Arch Linux + Hyprland/Wayland. It does not replace the application, its UI, its
assets, its navigation, or its logic.

> **Current status:** the project and Codemagic configuration are locally
> validated. A signed IPA has **not** been produced yet. Creating one requires
> an Apple Developer Program membership and Apple signing files configured in
> Codemagic. iOS compilation itself must run on macOS and has not been executed
> on this Linux machine.

---

## 1. Project inspection results

| Item | Value |
|---|---|
| Application name | **ROBOT IT** |
| Flutter package name | `robot_it` |
| Primary project directory | `/home/whoami/robot_it_flutter` |
| Second copy found | `/home/whoami/1234234234/robot_it_flutter` (clean duplicate; not modified) |
| Flutter SDK | **3.50.2** stable, at `/home/whoami/flutter` |
| Dart SDK | **3.14.2** (bundled with Flutter 3.50.2) |
| DevTools | 2.61.0 |
| App version | `1.0.0+1` (`pubspec.yaml`) |
| Entry point | `lib/main.dart` |
| Dart SDK constraint | `^3.14.2` |
| iOS display name | `ROBOT IT` (`CFBundleDisplayName`) |
| iOS Bundle Identifier | `com.robotit.robotit` |
| Android application ID | `com.robotit.robot_it` |
| iOS deployment target | **15.0** |
| iOS project style | Xcode project with Flutter Swift Package Manager integration; **no `ios/Podfile`** |
| Local Git state at inspection | No Git repository existed. A local repository was created and the original state was committed before the iOS/CI changes. |
| Remote Git state | No remote configured. Nothing was pushed. |

### Application structure preserved

The application contains its original screens, state store, localization,
theme, demo data, widgets, fonts, and images:

```text
lib/
├── app.dart
├── main.dart
├── core/          # localization, theme, utilities, shared widgets
├── data/          # models and demo data
├── state/         # AppStore + shared_preferences persistence
└── features/      # splash, shell, home, explore, competitions,
                   # requests, workspace, admin, account, common
```

No Dart source file, asset, font, screen, route, translation, or application
logic was changed for this iOS work.

### Dependencies and iOS compatibility

| Package | Version | iOS relevance |
|---|---|---|
| `flutter` / `flutter_localizations` | SDK | Pure Flutter SDK |
| `material_ui` | 1.12.0 | Pure Dart UI package; Flutter >= 3.47 |
| `cupertino_ui` | 1.1.7 | Pure Dart UI package; Flutter >= 3.47 |
| `provider` | 6.1.5+1 | Pure Dart |
| `shared_preferences` | 2.5.6 | Uses `shared_preferences_foundation` on iOS |
| `url_launcher` | 6.3.3 | Uses `url_launcher_ios` on iOS |
| `intl` | 0.20.3 | Pure Dart |
| `cupertino_icons` | 1.0.9 | Font asset |
| `flutter_lints` (dev) | 6.0.0 | Pure Dart |
| `flutter_test` (dev) | SDK | Tests only |

Native iOS plugin versions resolved by `pubspec.lock`:

- `shared_preferences_foundation` **2.6.2** — minimum iOS 13.0
- `url_launcher_ios` **6.4.2** — minimum iOS 13.0

Both are below the app's iOS 15.0 deployment target and are compatible. The app
does not use camera, photo library, location, contacts, microphone, Bluetooth,
push notifications, or in-app web views, so no privacy usage strings or
capabilities were invented.

`url_launcher` is used only with `https://` and `mailto:` URLs through
`AppUtils.openUrl`; it launches the external browser or mail app. No
`LSApplicationQueriesSchemes` entry is required because the app does not call
`canLaunchUrl` for custom schemes.

### Assets verified

| File | Result |
|---|---|
| `assets/fonts/Cairo.ttf` | Valid TrueType font |
| `assets/fonts/SpaceGrotesk.ttf` | Valid TrueType font |
| `assets/images/hero.jpg` | Valid JPEG, 1376×768 |
| `assets/images/logo.jpg` | Valid JPEG, 1254×1254 |
| iOS AppIcon set | All required iPhone/iPad/1024 sizes present |
| App Store 1024 icon | 1024×1024, RGB, **no alpha channel** (App Store compatible) |
| Launch images | Present and correctly sized |

### iOS configuration inspected

- `ios/Runner/` — present
- `ios/Runner.xcodeproj` — present
- `ios/Runner.xcworkspace` — present
- `ios/Runner/Info.plist` — present
- `ios/Runner/AppDelegate.swift` — present
- `ios/Runner/SceneDelegate.swift` — present (Flutter 3.50 UIScene template)
- `ios/Runner/Assets.xcassets` — present
- `ios/Runner/Base.lproj/LaunchScreen.storyboard` — present
- `ios/RunnerTests/RunnerTests.swift` — present
- `ios/Flutter/AppFrameworkInfo.plist` — present
- `ios/Flutter/Debug.xcconfig` and `Release.xcconfig` — present
- `ios/Podfile` — **not present** (expected for this SwiftPM-based Flutter 3.50 project)
- Flutter-generated Swift package — generated under `ios/Flutter/ephemeral/`; this directory is intentionally not committed
- Bundle Identifier — `com.robotit.robotit` in all Runner configurations
- Signing — automatic signing style for the test target; no Team or signing
  certificate is committed
- Deployment target — 15.0 in the project and Runner configurations
- Device family — iPhone and iPad (`1,2`)

### Problems and gaps discovered

1. **No iOS build had been run on macOS.** The Linux host cannot compile iOS.
   This is a platform limitation, not an application error.
2. **No Code signing identity was configured.** There are no certificates,
   provisioning profiles, or Apple Developer Team in the project. This is
   intentional: private signing material must never be committed.
3. **No Git repository existed.** The project was not under version control.
   A local repository was initialized with the original files committed first.
4. **No `codemagic.yaml` existed.** It was created.
5. **The root `.gitignore` did not exclude iOS generated files, Android local
   configuration, or signing material.** It was extended.
6. **No privacy permissions were missing.** The app's current feature set does
   not require any privacy usage description.
7. **No `ITSAppUsesNonExemptEncryption` declaration existed.** It was added as
   `false` to avoid an App Store Connect export-compliance prompt. The app uses
   no custom cryptography; only HTTPS/system encryption.
8. **The project uses Swift Package Manager, not CocoaPods.** Do not add a
   `Podfile` "just because" a Flutter tutorial expects one. `flutter pub get`
   regenerates the plugin Swift package on macOS.

---

## 2. iOS compatibility status

**Compatible with iOS 15.0 and later**, subject to a macOS/Xcode build
verification.

- Flutter 3.50.2 supports iOS 15–27.
- The project deployment target is exactly iOS 15.0, which also satisfies
  Xcode 27's minimum deployment target.
- The two native plugins support iOS 13.0+, so they are below the app target.
- The app uses no native iOS capability that needs an entitlement.
- The generated Swift package declares `.iOS("15.0")` and includes the plugin
  dependencies when generated on macOS.
- The Xcode scheme builds the `Runner` target for archiving; `RunnerTests` is
  a test target and is not part of the distributed app.

`codemagic.yaml` pins **Xcode 26.6** for a conservative first cloud build.
Flutter 3.50.2 also supports the newer Xcode 27 line. Apple will require apps
uploaded from April 2027 to be built with the iOS 27 SDK, so plan to change
`xcode: "26.6"` to `xcode: "27.2"` after the first successful cloud builds and
re-verify the app. Do not change Xcode and Flutter versions at the same time
while diagnosing a build failure.

### What cannot be verified on Linux

The following require a macOS cloud build and are **not claimed as successful**:

- Xcode project compilation and archive creation
- Swift Package Manager resolution on macOS
- CocoaPods/Podfile behavior (not applicable unless Flutter generates one)
- Code signing, provisioning-profile application, and IPA export
- Installation on a physical iPhone
- TestFlight processing and App Store review

The Codemagic configuration is designed to surface those failures with clear
step names and logs.

---

## 3. Changes made

### Files created

| File | Purpose |
|---|---|
| `codemagic.yaml` | Codemagic workflows for validation, unsigned compile, signed IPA, Ad Hoc, and TestFlight upload |
| `IOS_BUILD_GUIDE.md` | This guide |

### Files modified

| File | Change | Affects app behavior? |
|---|---|---|
| `.gitignore` | Excludes generated/build files, Android local config, iOS generated files, signing material, `.env` secrets, and local `release/` artifacts | No |
| `ios/Runner/Info.plist` | Added `ITSAppUsesNonExemptEncryption = false` | No |
| `README.md` | Added a link to this guide from the iOS build section | No |
| `IOS_BUILD.md` | Added a note that Codemagic cloud builds are documented in this guide | No |

### Files intentionally not changed

- `lib/**` — no UI, logic, navigation, localization, or state changes
- `assets/**` — no asset replacement
- `pubspec.yaml` and `pubspec.lock` — dependency set preserved
- `android/**` — Android configuration preserved
- `web/**` — web configuration preserved
- `test/**` — tests preserved
- `ios/Runner.xcodeproj/project.pbxproj` — no bundle ID, deployment target, or signing changes
- `ios/Runner/Assets.xcassets/**` — original icon and launch assets preserved
- `BUILD_IPA_ON_MAC.sh`, `START_HERE_AR.txt`, `SIGN_AND_INSTALL_AR.txt` — preserved

### Why the Info.plist key was added

`ITSAppUsesNonExemptEncryption` tells App Store Connect whether the app uses
non-exempt encryption. ROBOT IT uses only standard HTTPS networking and
`shared_preferences`; it does not implement custom cryptography. Declaring
`false` is accurate and removes a repeated export-compliance question during
TestFlight/App Store upload. If custom encryption is added later, review this
value before submitting.

### Local Git preservation

The original project was committed before the changes:

```bash
cd /home/whoami/robot_it_flutter
git log --oneline
```

The repository is local only. No remote was added and no branch was deleted or
force-pushed.

---

## 4. Local validation on Arch Linux

All commands below were run locally as the project owner, without `sudo`, and
without changing Hyprland, Wayland, or system-wide settings.

```bash
cd /home/whoami/robot_it_flutter
export PATH="$HOME/flutter/bin:$PATH"

flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test
```

### Results

| Check | Result |
|---|---|
| `flutter --version` | Flutter 3.50.2 stable, Dart 3.14.2 |
| `flutter doctor -v` | Flutter, Linux toolchain, connected Linux device, and network resources OK. Android cmdline-tools/licenses and Chrome are missing; both are unrelated to iOS. Xcode is correctly absent on Linux. |
| `flutter pub get` | Succeeded; dependencies downloaded/resolved. Six packages have newer versions outside current constraints; no upgrade was forced. |
| `flutter analyze` | **No issues found** |
| `flutter test` | **All 2 tests passed** (splash/brand test and main-tabs smoke test) |
| `codemagic.yaml` YAML parse | Passed |
| Codemagic JSON-schema validation | Passed against `https://codemagic.io/codemagic-schema.json` |
| `git status` | Clean after commit (see the repository history) |

`flutter doctor` output summary:

```text
[✓] Flutter (Channel stable, 3.50.2, on Arch Linux ...)
[!] Android toolchain — cmdline-tools missing and licenses unknown
[✗] Chrome — executable not found
[✓] Linux toolchain
[✓] Connected device (Linux desktop)
[✓] Network resources
```

The Android and Chrome warnings do not affect an iOS Codemagic build. No system
packages were installed and no Android licenses were accepted during this work.

### Local-only commands not run

- `xcodebuild`
- `pod install` (no Podfile; not applicable)
- `flutter build ipa`
- Any code-signing command

These require macOS/Xcode and, for signing, Apple credentials.

---

## 5. GitHub preparation

### 5.1 Inspect before publishing

```bash
cd /home/whoami/robot_it_flutter
git status
git log --oneline
git diff --stat
```

The repository currently has a baseline commit and a follow-up commit for the
iOS/CI changes. Nothing has been pushed.

### 5.2 Create the GitHub repository

Create an **empty** repository on GitHub, for example `robot-it`, and do **not**
initialize it with a README, `.gitignore`, or license. The local repository
already has history; an initialized remote would require an unnecessary merge.

Recommended visibility: **Private** until you have reviewed the repository.

### 5.3 Connect the local repository

SSH example:

```bash
cd /home/whoami/robot_it_flutter
git remote add origin git@github.com:YOUR_GITHUB_USER/robot-it.git
git branch -M main
git push -u origin main
```

HTTPS example:

```bash
git remote add origin https://github.com/YOUR_GITHUB_USER/robot-it.git
git push -u origin main
```

**Do not run the push command until you approve publishing the repository.**
This guide does not push anything. Never use `git push --force`.

### 5.4 What is excluded from Git

The updated `.gitignore` excludes:

- `build/`, `.dart_tool/`, `.flutter-plugins-dependencies`
- Android `local.properties`, `.gradle/`, `key.properties`, `*.jks`, `*.keystore`
- iOS `Pods/`, `.symlinks/`, `Flutter/ephemeral/`, generated xcconfigs and
  plugin registrants, `xcuserdata/`
- `*.p12`, `*.mobileprovision`, `*.provisionprofile`, `*.cer`, `*.pem`, `*.p8`
- `.env` files (except a future `.env.example`)
- `release/` prebuilt APK/ZIP deliverables

The existing `release/` files remain on disk. They are simply not committed.
If you want to distribute them through GitHub, attach them to a GitHub Release
instead of committing a 54 MB APK.

### 5.5 Check for leaked secrets before pushing

```bash
git ls-files | grep -Ei '\.(p12|mobileprovision|provisionprofile|cer|pem|p8|jks|keystore)$' || echo "No signing files tracked"
git grep -nEi 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|password\s*=|api[_-]?key' -- . \
  ':!pubspec.lock' ':!firebase/firestore.rules' || true
```

Review any matches manually. Do not paste Apple credentials into issues,
commits, README files, or chat.

---

## 6. Connecting GitHub to Codemagic

1. Sign in at <https://codemagic.io/> with the GitHub account that owns the
   repository.
2. Add the application: **Applications → Add application**.
3. Choose **GitHub**, authorize Codemagic's GitHub App, and select the
   `robot-it` repository.
4. Select the **Flutter** project type.
5. Choose **codemagic.yaml** as the build configuration. The file is already at
   the repository root.
6. Select the **personal** team (or the team that has the signing credentials).
7. If Codemagic does not see the YAML, confirm the file is named exactly
   `codemagic.yaml` at the repository root and that you selected the correct
   branch.

Codemagic uses the repository's `main` branch. The `validate` workflow is
configured to run automatically on pushes and pull requests to `main`; the
iOS build/signing workflows are manual-only by design.

### Workflow map

| Workflow | Purpose | Apple account needed? | Trigger |
|---|---|---|---|
| `validate` | `flutter analyze` + `flutter test` | No | Push/PR to `main`, or manual |
| `ios-unsigned` | Release compile without signing; produces an unsigned IPA and `.app` | No | Manual |
| `ios-app-store` | Signed IPA for App Store/TestFlight upload | Yes | Manual |
| `ios-adhoc` | Signed IPA for registered test devices | Yes | Manual |
| `ios-testflight` | Signed IPA + upload to App Store Connect | Yes | Manual |

`ios-unsigned` is the first cloud build to run after connecting the repo. It
proves that the Xcode/SwiftPM build works without requiring Apple credentials.
It does **not** produce an installable iPhone app.

---

## 7. Triggering and monitoring a build

### Start a build manually

1. Open the application in Codemagic.
2. Click **Start new build**.
3. Select the branch (`main`).
4. Select the workflow:
   - `A - Validate project (analyze + tests)` first
   - then `B - iOS release compile (unsigned)`
   - signed workflows only after Apple signing is configured
5. Click **Start build**.

### Monitor

- The build page shows each named step from `codemagic.yaml`.
- Expand a step to see its full log.
- Failed steps stop the workflow; the failing command and exit code are shown.
- Xcode build logs are collected from `/tmp/xcodebuild_logs/*.log` and attached
  as artifacts when present.
- A signing failure in a signed workflow is a credential/profile problem unless
  the log explicitly names a project or compile error.

### Automatic validation

The `validate` workflow runs on pushes and pull requests targeting `main` once
the GitHub webhook is configured. To create/repair the webhook, open the
application in Codemagic and use **Webhooks → Create webhook**. If you do not
want automatic builds, remove the `triggering` section from `validate`; manual
builds still work.

---

## 8. Apple code signing

### 8.1 Membership requirement

A signed IPA that can be installed on a physical iPhone or uploaded to
TestFlight/App Store requires the **Apple Developer Program** (currently
US$99/year; verify current pricing). A free Apple ID can sign apps only through
a local Mac/Xcode workflow for a 7-day personal build; it cannot provide the
distribution certificate and profile that Codemagic needs for a signed IPA.

No Apple account, certificate, profile, or subscription was purchased or
created during this task.

### 8.2 Register the App ID

In **Apple Developer Portal → Certificates, Identifiers & Profiles → Identifiers**:

1. Create an App ID for `com.robotit.robotit` if it does not exist.
2. The current app needs no special capabilities (no push, no associated
   domains, no app groups).
3. If the Bundle ID is already taken by another team, you must either use your
   own unique Bundle ID or obtain access to the existing one. If you change it,
   change it consistently in:
   - `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`)
   - `codemagic.yaml` (`ios_signing.bundle_identifier`)
   - Apple Developer Portal App ID
   - App Store Connect app record
   Do not change it casually; the existing value is `com.robotit.robotit`.

### 8.3 Create the App Store Connect app record

In **App Store Connect → My Apps → + → New App**:

- Platform: iOS
- Name: `ROBOT IT`
- Primary language: Arabic (or your preference)
- Bundle ID: `com.robotit.robotit`
- SKU: any internal unique value, for example `robotit-ios-001`

An app record is required before TestFlight uploads. The first version can be
uploaded by Codemagic after signing works; App Store metadata/screenshots can
be completed later.

### 8.4 Create an App Store Connect API key

In **App Store Connect → Users and Access → Integrations → App Store Connect API**:

1. Create a key with **App Manager** access.
2. Record the **Issuer ID** and **Key ID**.
3. Download the `.p8` private key immediately; Apple allows the download only
   once.
4. Store it in a password manager or secure secret store. Never commit it.

### 8.5 Add the key to Codemagic

1. Codemagic **Team settings → Team integrations → Developer Portal**.
2. Add the API key: issuer ID, key ID, and `.p8` file.
3. Use the reference name **`RobotIT_AppStoreConnect`** if you want to use the
   `ios-testflight` workflow unchanged. The name in `codemagic.yaml` must match
   the reference name exactly; it is not a secret.
4. Save.

Codemagic uses this integration to fetch/create distribution certificates and
profiles when `ios_signing` is configured.

### 8.6 Configure code signing identities

There are two supported approaches. Choose one.

#### Automatic signing (recommended)

1. Codemagic **Team settings → codemagic.yaml settings → Code signing identities**.
2. With the Developer Portal integration available, Codemagic can generate or
   fetch an **Apple Distribution** certificate and matching provisioning
   profiles.
3. For App Store/TestFlight, use an **App Store** distribution profile.
4. For direct device testing, use an **Ad Hoc** profile and register each test
   device UDID in the Apple Developer Portal first.
5. The `ios_signing` blocks in `codemagic.yaml` already reference:
   - `distribution_type: app_store` for `ios-app-store` and `ios-testflight`
   - `distribution_type: ad_hoc` for `ios-adhoc`
   - `bundle_identifier: com.robotit.robotit`

#### Manual signing

1. Create/export an **Apple Distribution** certificate as a password-protected
   `.p12` containing the private key.
2. Create matching provisioning profiles in the Apple Developer Portal:
   - App Store profile for `com.robotit.robotit`
   - Ad Hoc profile for `com.robotit.robotit` with registered devices
3. Upload the `.p12`, its password, and the `.mobileprovision` file(s) under
   **Code signing identities**.
4. Keep the certificate password only in Codemagic's secure UI; never in
   `codemagic.yaml`.

The project has no app extensions, so only the main app profile is required.
`RunnerTests` is a unit-test target and is not distributed.

### 8.7 Signing commands in the workflow

The signed workflows run:

```bash
xcode-project use-profiles --archive-method app-store   # or ad-hoc
flutter build ipa --release \
  --build-number="${BUILD_NUMBER}" \
  --export-options-plist="$HOME/export_options.plist"
```

`xcode-project use-profiles` applies the profiles fetched by Codemagic and
generates the export-options plist. The workflow then extracts the IPA and runs
`codesign --verify --deep --strict` as a sanity check.

Codemagic's `BUILD_NUMBER` is used as the iOS build number so repeated uploads
do not collide. The marketing version remains `1.0.0` from `pubspec.yaml`.

---

## 9. Artifacts and the IPA

### Artifact paths

| Workflow | Artifacts |
|---|---|
| `ios-unsigned` | `build/ios/ipa/ROBOT-IT-unsigned.ipa`, `build/ios/iphoneos/Runner.app`, `/tmp/xcodebuild_logs/*.log` |
| `ios-app-store` | `build/ios/ipa/*.ipa`, `build/ios/archive/*.xcarchive`, `/tmp/xcodebuild_logs/*.log` |
| `ios-adhoc` | `build/ios/ipa/*.ipa`, `build/ios/archive/*.xcarchive`, `/tmp/xcodebuild_logs/*.log` |
| `ios-testflight` | Same as signed App Store, then uploaded to App Store Connect |

### Download

1. Open the completed build in Codemagic.
2. Open the **Artifacts** section.
3. Download the `.ipa` (and `.xcarchive` if you need symbols).
4. Personal accounts retain build artifacts for 30 days; download and archive
   release artifacts yourself.

### Verify locally on Arch Linux

```bash
cd /path/to/downloaded
sha256sum *.ipa
unzip -l ROBOT-IT-unsigned.ipa | head -30
```

A structurally valid IPA contains `Payload/Runner.app/`. On macOS you can also
verify the signature:

```bash
codesign --verify --deep --strict --verbose=2 Payload/Runner.app
```

### Unsigned vs signed — important distinction

| Type | Can it be installed directly on an iPhone? | What it is for |
|---|---|---|
| Unsigned IPA from `ios-unsigned` | **No** | Compile verification, inspection, or re-signing with Sideloadly/AltStore |
| Signed App Store IPA from `ios-app-store` | Not by double-clicking; upload to App Store Connect/TestFlight | TestFlight/App Store distribution |
| Signed Ad Hoc IPA from `ios-adhoc` | Yes, on registered devices | Direct testing on known UDIDs |
| TestFlight build | Yes, through the TestFlight app after processing | Beta testing |

**An unsigned IPA is not an installable app.** The workflow labels it
`ROBOT-IT-unsigned.ipa` and prints a warning for this reason.

---

## 10. Installing and testing on an iPhone

### Option A — Unsigned IPA + free Apple ID (no paid membership)

This is the only path that can use a free Apple ID, and it requires a Mac or
Windows machine with Sideloadly/AltStore (or a Mac with Xcode). Codemagic alone
cannot install the unsigned file.

1. Download the unsigned IPA from Codemagic.
2. Use **Sideloadly** (Windows/macOS) or **AltStore/SideStore**.
3. Sign it with your Apple ID. The free personal team build expires after
   **7 days**; re-sign to continue testing.
4. On the iPhone, trust the developer under
   **Settings → General → VPN & Device Management**.
5. Some tools may change the Bundle ID for a free personal team. That is a
   local test workaround, not the production identity.

This path is suitable for a quick UI check, not for TestFlight or long-term
distribution.

### Option B — Ad Hoc signed IPA (paid membership)

1. Register each test iPhone's UDID in the Apple Developer Portal.
2. Create/download an Ad Hoc provisioning profile containing those devices.
3. Configure the profile in Codemagic and run `ios-adhoc`.
4. Download the signed IPA.
5. Install with **Apple Configurator**, **Xcode → Window → Devices and
   Simulators**, or an HTTPS OTA manifest. A plain file transfer to the iPhone
   is not enough; iOS requires the signed profile and a valid installation
   method.

Ad Hoc builds work only on devices included in the profile. The profile expires
and must be renewed.

### Option C — TestFlight (paid membership, recommended for testers)

1. Configure App Store signing and the App Store Connect integration.
2. Run `ios-testflight`.
3. Codemagic uploads the IPA to App Store Connect.
4. Wait for Apple processing, then open **TestFlight** in App Store Connect.
5. Add internal testers (no beta review for internal testing) or external
   testers (external testing requires Apple beta review).
6. Testers install the **TestFlight** app from the App Store and accept the
   invitation.

The `ios-testflight` workflow uploads only; it does **not** auto-submit for beta
review (`submit_to_testflight: false`). This is deliberate. Change it to `true`
only when you are ready for review.

### Option D — App Store

Requires paid membership, App Store metadata, screenshots, privacy information,
and Apple review. Not configured by this task.

### Free-plan reality

A free Apple ID cannot be used for Codemagic's cloud distribution signing. It
can only sign a local Xcode/Sideloadly build for 7 days. If you need TestFlight
or a directly installable signed IPA from Codemagic, the Apple Developer
Program membership is unavoidable.

---

## 11. Codemagic free-plan limits and costs

As of December 2026 (verify current pricing before relying on it):

- Personal Codemagic accounts receive **500 free macOS M2 minutes per month**,
  reset on the 1st.
- Linux and Windows machines do **not** have free minutes.
- This configuration uses `mac_mini_m2` for every workflow, including
  validation, to stay within the personal free tier.
- Overage on macOS M2 is about **US$0.095/minute**.
- Personal build history/artifact retention is **30 days**.
- Apple Developer Program membership is a separate **US$99/year** (approximately;
  regional pricing may differ).
- No subscription, paid Codemagic option, or Apple membership was purchased or
  enabled by this work.

A typical validation build is a few minutes; an iOS archive/sign build can be
longer. Monitor usage under **Billing** in Codemagic. The signed workflows are
manual-only so they do not silently consume minutes.

---

## 12. Troubleshooting

| Symptom | Likely cause | Action |
|---|---|---|
| `No signing certificate` / no profiles | No signing files in Codemagic, or wrong Bundle ID | Configure Code signing identities for `com.robotit.robotit`; verify the App ID exists in the Apple portal |
| `No profiles for 'com.robotit.robotit' were found` | Profile missing, expired, or Bundle ID mismatch | Recreate the App Store/Ad Hoc profile for the exact Bundle ID and re-upload/fetch it |
| `Provisioning profile doesn't include signing certificate` | Certificate and profile do not match | Upload the `.p12` that contains the profile's certificate private key, or let Codemagic regenerate both |
| `The bundle identifier is not available` | App ID belongs to another team | Use a unique Bundle ID consistently, or resolve ownership in the Apple portal |
| TestFlight upload fails because no app exists | No App Store Connect app record | Create the app record with Bundle ID `com.robotit.robotit` |
| `The provided entity includes an attribute with a value that has already been used` (build number) | Duplicate iOS build number | Let `BUILD_NUMBER` come from Codemagic, or increment it manually |
| `Xcode requires at least iOS 15.0` | Deployment target too low | Already set to 15.0; do not lower it |
| `No such module 'shared_preferences_foundation'` or SPM resolution error | Generated Swift package missing/stale | Run `flutter clean && flutter pub get` on macOS; do not add a Podfile unless Flutter actually generates one |
| `CocoaPods not installed` | A Podfile was added later | The workflow installs pods when `ios/Podfile` exists; ensure `cocoapods: default` is present |
| `Runner.xcworkspace` missing | Incomplete checkout | The workspace is tracked; verify `.gitignore` did not exclude it |
| App Store icon rejected for alpha | Icon has transparency | The current 1024 icon is RGB with no alpha; regenerate without alpha if replaced later |
| `Invalid Bundle. The bundle at ... does not support the minimum OS Version` | Deployment target/plugin mismatch | Keep iOS 15.0; verify plugin minimums |
| TestFlight "Missing Compliance" | Export compliance not answered | `ITSAppUsesNonExemptEncryption=false` is now set; if you add custom crypto, answer accurately |
| Build fails at `xcodebuild -list` with SPM/legacy build locations | Xcode project build-location setting | Use Codemagic's default project settings; do not set legacy build locations |
| `flutter analyze` fails after a dependency change | New lint/deprecation | Fix the code or pin the previous dependency; do not silently upgrade Flutter/Dart |
| `flutter test` fails | Real test regression or missing mock | Reproduce locally with `flutter test`; the current two tests pass |
| Build log says `No ios/Podfile found` | Expected | Flutter 3.50 uses Swift Package Manager; not an error |
| `xcodebuild: error: Unable to find a destination` | Simulator/device selection in a custom command | The workflow uses `flutter build ipa`; do not add simulator-only commands |
| Codemagic cannot find `codemagic.yaml` | Wrong filename/location/branch | File must be at repository root on the selected branch |
| `ios-testflight` fails at publishing | Missing `RobotIT_AppStoreConnect` integration or API key permissions | Create the Developer Portal integration with App Manager access, or rename the reference in YAML |

### Safe cleanup commands

On macOS/Codemagic or locally for Dart-only issues:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
```

Do not run destructive commands on `lib/`, `assets/`, `ios/Runner/`, or the
Apple signing material. Do not delete `ios/Runner.xcodeproj` or
`ios/Runner.xcworkspace` to "regenerate" the project; that would risk the
existing app identity and assets.

---

## 13. Remaining manual steps

Do these in order.

1. **Review the local changes**
   ```bash
   cd /home/whoami/robot_it_flutter
   git status
   git diff HEAD~1 --stat
   ```
2. **Run the local checks again** (optional but recommended):
   ```bash
   export PATH="$HOME/flutter/bin:$PATH"
   flutter pub get
   flutter analyze
   flutter test
   ```
3. **Create an empty GitHub repository** and push only after you approve
   publishing. Use the commands in section 5. Nothing has been pushed.
4. **Connect the repository to Codemagic** (section 6).
5. **Run `A - Validate project`** and confirm it passes in the cloud.
6. **Run `B - iOS release compile (unsigned)`**. This is the first real macOS
   compile check. Download the unsigned IPA only for inspection; do not try to
   install it directly.
7. **Enroll in the Apple Developer Program** if you need a signed IPA,
   TestFlight, or Ad Hoc distribution. This is a paid Apple service; it was not
   purchased for you.
8. **Create the App ID, App Store Connect app record, and API key** (section 8).
9. **Add the Developer Portal integration and signing identities in Codemagic**.
10. **Run `C/D - Signed IPA (App Store distribution)`** and download the signed
    IPA.
11. **Run `E - Upload to App Store Connect / TestFlight`** after you have an app
    record and are ready to upload. Then assign the build to testers in App
    Store Connect.
12. **Test on a physical iPhone** using TestFlight (paid) or Ad Hoc (paid,
    registered device), or re-sign the unsigned IPA locally with a free Apple ID
    for a 7-day test build.
13. **Keep signing material out of Git.** Back up certificates/profiles in a
    secure vault. Revoke API keys/certificates if they are ever exposed.

---

## 14. Final status

### NEEDS APPLE SIGNING CONFIGURATION

The project itself is preserved and locally validated:

- `flutter pub get` succeeds.
- `flutter analyze` reports no issues.
- Both existing tests pass.
- The iOS project, bundle ID, deployment target, assets, icons, and native
  plugins are consistent.
- `codemagic.yaml` is YAML-valid and passes the Codemagic JSON schema.
- The GitHub-ready local repository exists, with no remote and no push.

The following are still required and are **not** claimed as done:

- A macOS Codemagic run to verify the iOS compile.
- An Apple Developer Program membership.
- An App ID, App Store Connect app record, API key, distribution certificate,
  and provisioning profile.
- Codemagic Developer Portal/code-signing configuration.
- A signed IPA, TestFlight upload, and physical-device installation test.

Once the signing configuration exists, run `ios-app-store` (or `ios-adhoc` for
registered devices) to obtain a signed IPA. Until then, the correct status is
**NEEDS APPLE SIGNING CONFIGURATION**, not "IPA ready."

---

## Appendix A — Quick command reference

```bash
# Local Linux checks
cd /home/whoami/robot_it_flutter
export PATH="$HOME/flutter/bin:$PATH"
flutter --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test

# Git review
git status
git log --oneline
git remote -v
git diff --stat

# YAML syntax check (Python)
python3 -c "import yaml; yaml.safe_load(open('codemagic.yaml')); print('YAML OK')"
```

On macOS/Codemagic, the signed workflow equivalent is:

```bash
flutter pub get
xcode-project use-profiles --archive-method app-store
flutter build ipa --release \
  --build-number="$BUILD_NUMBER" \
  --export-options-plist="$HOME/export_options.plist"
```

## Appendix B — Security rules

- Never commit `.p12`, `.mobileprovision`, `.p8`, `.cer`, `.pem`, `.jks`,
  `.keystore`, `key.properties`, `.env`, or passwords.
- Never put Apple credentials in `codemagic.yaml`; use Codemagic secure
  environment variables and the Developer Portal integration.
- Never force-push or delete branches.
- Never upload the repository or signing material to a third party without
  explicit approval.
- Verify the Bundle ID in Apple, Xcode, Codemagic, and App Store Connect before
  uploading.
- Keep the `.p8` API key in a vault; it cannot be downloaded again from Apple.

## Appendix C — Project identity summary

```text
Application:        ROBOT IT
Flutter package:    robot_it
Version:            1.0.0+1
Entry point:        lib/main.dart
iOS Bundle ID:      com.robotit.robotit
iOS display name:   ROBOT IT
iOS deployment:     15.0
Android app ID:     com.robotit.robot_it
Flutter:            3.50.2 stable
Dart:               3.14.2
Build provider:     Codemagic macOS (mac_mini_m2)
Signing:            Apple Developer Program required for signed IPA
```
