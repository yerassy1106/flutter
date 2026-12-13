# users_api

Users directory app (list, details, offline cache, profile).

## Run and build

    flutter run                                            # defaults
    flutter run --dart-define=USE_FAKES=true               # no network, fake users
    flutter run --dart-define-from-file=env/local.json     # local environment
    flutter build apk --release --dart-define-from-file=env/prod.json

## Pre-release checklist (v1.0.1+2)

**Identity and version**
- [x] applicationId is final, reverse-domain — `kz.ayaulym.users`
- [x] version name / `+N` bumped — `1.0.1+2` (was `1.0.0+1`)
- [x] app name and icon are mine — "Users", `assets/icon/icon.png`
- [x] splash configured for Android 12+ — `flutter_native_splash` `android_12:` block

**Code and config**
- [x] analyze 0, format clean, tests green — `flutter analyze`, `dart format .`, `flutter test` (11)
- [x] no `print()`; logs gated by kDebugMode — `Select-String "print\("` prints nothing
- [x] no secrets in code or repo; env file gitignored — `git log ... | Select-String "jks|key.properties"` is empty
- [x] permissions: only what I use — INTERNET, CAMERA; iOS `NSCameraUsageDescription` written
- [x] https only; timeout on every request — `api_client.dart` (`https://`, 10 s timeout)

**Build and test**
- [x] release build with the production dart-define — `--dart-define-from-file=env/prod.json`
- [x] `--obfuscate` + `--split-debug-info`; symbols archived — `releases/1.0.1+2/symbols`
- [x] installed from the APK on a real phone over mobile data — `screenshot_about_release.png`
- [x] first launch, offline launch, denied permission, rotate — checked on the phone
- [x] About screen shows the right version and host — `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`

Release: https://github.com/OishyAyaulym/flutter_pr/releases/tag/v1.0.1 (`screenshot_release_page.png`)