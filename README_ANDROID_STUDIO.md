# PadhneSathi — Android Studio / Flutter Project

This is the complete Flutter project. Import the **PadhneSathiApp** folder in Android Studio (not the ZIP and not only the `android` subfolder).

## Requirements
- Flutter SDK 3.x with Dart >= 3.3
- Android Studio with Android SDK 35
- JDK 17

## Import
1. Extract the ZIP.
2. Android Studio → Open → select `PadhneSathiApp`.
3. Allow Gradle/Flutter to sync.
4. Run `flutter pub get`.
5. Connect an Android device/emulator and Run.

## Release APK
```bash
flutter clean
flutter pub get
flutter build apk --release
```
APK:
`build/app/outputs/flutter-apk/app-release.apk`

## Play Store AAB
```bash
flutter build appbundle --release
```

## Production signing
1. Put your keystore at `android/keystore/padhnesathi-release.jks`.
2. Copy `android/key.properties.example` to `android/key.properties`.
3. Fill in the real passwords and alias.
4. Update `android/app/build.gradle` to use the release signing config before publishing.

The project currently keeps the debug release signing fallback so a local release APK can be built without a production key. **Do not publish that APK to Google Play.**

## Firebase
`android/app/google-services.json` is included for the configured application ID `com.padhnesathi.app`.

## Important
Do not commit `android/key.properties` or any `.jks`/`.keystore` file.
