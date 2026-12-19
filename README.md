# D-Vault Prototype (v1.0.0)

A front-end-only prototype of D-Vault, an Android app for private, encrypted vaults.

This is **not** a working app. There is no encryption, storage, database or backend logic. Every screen of the app is here, but nearly all actions show a "coming soon" message. Nothing you type is saved, and every launch starts with the setup wizard again.

## What works

- **Hold-key navigation.** On the lock screen, press and hold a number for 1.5 s:
  - **1**: New vault
  - **2**: Settings
  - **3**: Recovery image (shows "coming soon")

  The numbers and the hold time can be changed in the setup wizard and under Settings → Secret shortcuts. If you pick a number that is already in use, the two shortcuts swap.
- **Moving between screens:** setup wizard → new vault (name, then PIN typed twice) → vault (Media, Files and Notes tabs) → vault settings, note editor and lock screen.

## Coming soon

PIN unlock, duress PIN, adding and viewing files, saving notes, export and import, recovery images, auto-lock, screenshot blocking, uninstall protection and the app disguise.

## Build and run

```bash
flutter pub get
flutter run                      # on a connected device or emulator
flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
```

The app id is `com.duressvault.prototype`, so the prototype can be installed alongside a real D-Vault install. Release builds are signed with the debug key, which is fine for a demo but not for publishing.

## Project layout

```
lib/
  main.dart                    routes
  state/app_controller.dart    in-memory state: hold keys, demo vault name
  state/models.dart            display models (always empty here)
  ui/                          screens and shared widgets
```
