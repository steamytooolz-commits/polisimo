# Polisim

A single-player political life simulator for Android, written in Flutter.

## Get the app

Every push to `main` builds an installable APK in GitHub Actions:

- Open the **Actions** tab, pick the newest **Build Polisim APK** run, and download the `polisim-debug-apk` artifact, or
- Download the APK directly from the [latest-apk release](../../releases/tag/latest-apk).

On the phone, allow "install unknown apps" for your browser/file manager, then open the downloaded `.apk`.

## Build locally

```bash
flutter pub get
flutter build apk --debug
```

The APK lands in `build/app/outputs/flutter-apk/app-debug.apk`.
