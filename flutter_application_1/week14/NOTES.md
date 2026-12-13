# Practice 14 — Ship It

## Level 1: Identity and version

**applicationId:** `kz.ayaulym.users` (namespace is the same). It is the app's identity
for Android and the store: change it and the store sees a different app that cannot
update the old one, so it is set once, in reverse-domain form, before the first release.
`minSdk`, `targetSdk`, `versionCode` and `versionName` are not typed in Gradle: they
are read from `flutter.*`, which takes them from `pubspec.yaml`.

**`version: 1.0.1+2` — what each half is for:**

| Part | Meaning | Who reads it | Must change on every upload? |
| --- | --- | --- | --- |
| `1.0.1` | version name (Android `versionName`, iOS `CFBundleShortVersionString`) | people: shown in the store and in the About screen, support asks for it | No, only when users should notice a change (MAJOR.minor.patch) |
| `+2` | build number (Android `versionCode`, iOS `CFBundleVersion`) | the store | **Yes, always**, even for a test build: the store rejects an upload whose number is not greater than the last one |

**Experiment: breaking it on purpose.** I hard-coded `versionCode = 1` in
`android/app/build.gradle.kts` and set `version: 1.0.1+3` in `pubspec.yaml`. On my phone
the About screen showed `1.0.1 (1)`: the version name came from pubspec, but the build
number came from Gradle. That is the third-upload rejection from the lecture: the store
would see build number 1 again and refuse it. I put `versionCode = flutter.versionCode`
back, and with `1.0.1+2` About shows `1.0.1 (2)`: one file changed.

Note: in Chrome the About screen showed `(3)` because the web build does not use Gradle,
so this experiment only works on Android.

**Other fix needed:** `compileSdk = 37` in `build.gradle.kts`, because the
`permission_handler_android` plugin requires compiling against Android SDK 37.

## Level 2: A key you never commit

`.gitignore` (`*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`) was
committed before the key existed. The keystore is `~/upload-keystore.jks`, outside the
project; backup: <куда ты его скопировала>.

Release signature (`apksigner verify --print-certs app-release.apk`):

    Signer #1 certificate DN: CN=Ayaulym, OU=Student, O=KBTU, L=Almaty, ST=Almaty, C=KZ

My first release build was signed with `CN=Android Debug`: Gradle still had
`getByName("debug")` and the build succeeded anyway, so a green build proves nothing
about the key. `keytool -printcert -jarfile` says "Not a signed jar file" because the
APK has only v2/v3 signatures; `apksigner` reads them.

**If I had committed the key and applicationId:** a classmate could sign their own APK
with my key and my applicationId; Android would accept it as an update of my app,
because the key proves "same author".

**Play App Signing:** my key becomes only the upload key. Google keeps the final signing
key and can reset a lost or leaked upload key, so users notice nothing. Without it a
lost key means a new applicationId and zero users.

**Scrubbing a file from history** (deleting it in a new commit is not enough):

    git filter-repo --path android/key.properties --path upload-keystore.jks --invert-paths
    git push --force --all

Collaborators re-clone, and the old key is treated as burned anyway.

## Level 3: One codebase, three environments

Only `lib/core/env.dart` calls `fromEnvironment` (grep prints only that file).
`main.dart` picks the repository with `Env.useFakes`; `ApiClient` takes `host` from outside.

**Why the developer switch cannot be done with `fromEnvironment`:** it is a `const`,
baked into the compiled code when the build runs: one value per build, nobody can change
it in the running app. A tester picking a host at runtime needs a variable: a value in
`shared_preferences`, changed by the user.

**Why it must never be visible in a release build:** a runtime host is a plain value on
the phone, so any user could point the app at another server and send it the token and
the data. It is gated with `if (kDebugMode)`, which the compiler removes from release.

## Level 4: icon, splash and name

Icon and splash come from `flutter_launcher_icons` and `flutter_native_splash`: the icon is
drawn by the launcher, the splash by the OS before Dart runs, so neither is a widget.
The generated platform files are committed.

App name: `android:label="Users"`, `CFBundleDisplayName` = Users.

INTERNET is declared in the main manifest. The debug manifest declares it for the tools
(hot reload), the release one does not. I removed the line on purpose, ran
`flutter run --release` with cleared data: the list showed the Offline view instantly
and forever, because the app cannot open a socket. I put it back and rebuilt.

## Level 5: The release

Command: `flutter build apk --release --split-per-abi --obfuscate
--split-debug-info=build/symbols --dart-define-from-file=env/prod.json`.
Sizes: `app-arm64-v8a-release.apk` = <X> MB; `app-debug.apk` = <Y> MB.
The `.aab` is built for the store and cannot be installed: it is not an APK.

**Crash log without the symbols:** every frame reads like
`#00 abs 0000007a3f2c1e4c _kDartIsolateSnapshotInstructions+0x1a2b4c` — obfuscated names
and raw addresses. With the symbols saved at build time it turns back into file names:

    flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols

Symbols differ per build, so they are archived with that exact APK in `releases/1.0.1+2/`
(gitignored, backed up in <куда>). Obfuscation is a speed bump, not encryption.