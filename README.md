# Pet Convenience (Flutter Prototype)

This is a minimal cross-platform Flutter prototype implementing pet profiles and reminders using local storage (shared_preferences). It is intended as an MVP scaffold.

Quick start

1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. From this directory run:

```bash
cd mobile_app
flutter pub get
flutter run
```

Notes
- This prototype uses `shared_preferences` for simple local persistence. For cloud sync, swap storage for Firebase/Firestore.
- Notifications are not fully configured; use `flutter_local_notifications` and platform setup for push scheduling (next steps).

What this repository includes
- `lib/` — Flutter sources (models, screens, services)
- `test/` — unit tests for storage logic

How to build locally (mobile)

Prerequisites
- Flutter SDK installed and on PATH (https://flutter.dev/docs/get-started/install)
- Android SDK / Xcode toolchains if building for Android/iOS

Build & run

```bash
cd mobile_app
flutter pub get
# To run on a connected Android device or emulator:
flutter run
# To run tests locally:
flutter test
```

CI (GitHub Actions)

This project contains a GitHub Actions workflow that runs `flutter pub get`, `flutter analyze`, and `flutter test` on push/PR. It helps catch build and test failures early.

Notifications and platform setup

- Android: add notification permissions and ensure `AndroidManifest.xml` contains the needed entries. The plugin `flutter_local_notifications` requires an app icon and proper channel setup. See: https://pub.dev/packages/flutter_local_notifications
- iOS: add `NSUserNotificationUsageDescription` entries to `Info.plist` and enable push notifications/capabilities if using remote notifications.
- Desktop (Linux) warning: the `flutter_local_notifications` package references a Linux implementation that may not be published for your environment. Tests use a mock and will pass; for desktop builds you may need to remove or guard the plugin.

Timezone-aware scheduling (what I added)

- The app now uses the `timezone` and `flutter_native_timezone` packages together with `flutter_local_notifications` to schedule notifications in the device's local timezone. This avoids DST and timezone-shift bugs when a user travels.
- Initialization and channel/permission requests are performed at startup by `Notifications.init()`.

Android manual steps

1. If your app targets Android 13+ (SDK 33+), add the runtime permission to `android/app/src/main/AndroidManifest.xml` inside the `<manifest>` element (example):

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

2. Provide a notification icon in `android/app/src/main/res/mipmap-*` (the template includes `ic_launcher`).

3. The app creates a notification channel `pet_reminders` at startup. No extra code required beyond installation and granting the permission at runtime.

iOS manual steps

1. In `ios/Runner/Info.plist` include a usage string if desired (local notifications don't strictly require a description entry, but it's good practice):

```xml
<key>NSUserNotificationUsageDescription</key>
<string>Used to send reminders about your pets.</string>
```

2. The app requests notification permissions at startup; you can adjust the permission prompt behavior in `lib/services/notifications.dart`.

If you need help wiring Android runtime permission prompts or testing notifications on a real device, tell me your target device (Android API level / iOS version) and I will add the sample code and a testing checklist.

Next steps you can request
- Full notification wiring with timezone-safe scheduling (android/iOS platform config)
- Firebase Auth + Firestore sync for cross-device data
- Photo upload and storage (image_picker + Firebase Storage)
- UI polish (edit/delete, calendar view)

Image picker notes

- This prototype now supports choosing or taking a photo for a pet using the `image_picker` plugin. In `PetForm` you can tap "Choose Photo" or "Take Photo" to pick an image which will be stored locally and used as the pet's photo.
- Platform notes:
	- Android: ensure `android/app/src/main/AndroidManifest.xml` includes camera/read permissions if you target older SDKs; modern Android grants runtime permissions.
	- iOS: add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` keys to `ios/Runner/Info.plist` with user-facing messages.
	- Desktop: `image_picker` has limited support on desktop platforms; picking may not work on Linux without extra setup. The form still accepts a manual photo path or URL.
		- Desktop/file picker: the app now includes a "Pick from device" button that uses the `file_picker` plugin to select local image files on Linux/Windows/macOS. This lets users add photos stored on their machine.

If you want, I can add CI badges or prepare release/build scripts for Android (.aab) and iOS (.ipa).
