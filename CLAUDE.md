# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

`mea_mobile` (product name **LCCA**) is a Flutter app for iOS/Android — a membership/syndicate app for MEA cabin crew and pilots. It also has a separate **vendor** mode. Flutter 3.29.x, Dart SDK ^3.7.0.

## Commands

```bash
flutter pub get                      # Install dependencies
flutter run                          # Run on connected device/emulator
flutter analyze                      # Static analysis / lint (flutter_lints)
flutter test                         # Run all tests
flutter test test/widget_test.dart   # Run a single test file
flutter build apk                    # Android build
flutter build ios                    # iOS build (macOS + Xcode)

# Regenerate Hive adapters (*.g.dart) after changing @HiveType models:
dart run build_runner build --delete-conflicting-outputs
```

There is currently no separate CI/lint config beyond `analysis_options.yaml` (default `flutter_lints`). The only test is a scaffold widget test.

## Architecture

### Layering
- **`lib/services/`** — all business logic and I/O. Services are plain classes, almost always **singletons** (`factory X() => _instance`). Screens talk to services; there is no Provider/Riverpod/Bloc state management (`lib/providers/` is empty). State lives in `StatefulWidget`s and is shared via singletons + `SharedPreferences`.
- **`lib/screens/`** — UI. Top-level screens plus `drawer_screens/`, `signup/`, `payment/`, `account/`, `vendor/`.
- **`lib/models/`** — plain data classes with `fromJson`/`toJson`. `NotificationModel` is the only Hive-persisted model (`notification_model.g.dart` is generated).
- **`lib/widgets/`** — shared UI components (nav bars, drawer, banners, dialogs).

### Networking
- **`ApiService`** (`lib/services/api/api_service.dart`) is the central Dio-based HTTP client (singleton). It auto-injects the `Authorization: Bearer <auth_token>` header via an interceptor that reads the token from `SharedPreferences` on every request, and normalizes error extraction into `ApiException`. All feature services should go through it (`get/post/put/delete/postMultipart`).
- **`ApiConstants.baseUrl`** (`lib/services/api/api_constants.dart`) = `https://mea.thirteencube.com` and holds the static `X-API-Key`. This is the real base URL used by `ApiService`.
- **`AppConfig.apiBaseUrl`** (`lib/config/app_config.dart`) is a *stale ngrok URL* and is NOT the live base URL — do not use it. Prefer `ApiConstants`.
- Some flows (e.g. profile update in `AuthService.updateUserProfile`) construct a **one-off `Dio` instance** instead of `ApiService` for finer control over multipart handling — follow the existing pattern when touching those.

### Auth & authorization
- **`AuthService`** (singleton) handles login/register/logout/profile, stores JWT under `auth_token` and user JSON under `user_data` in `SharedPreferences`. It validates JWT expiry locally by decoding the payload.
- Authorization is driven by **`UserModel.canAccess`** — a list of route/feature strings returned by the backend (also `roles`/`permissions`). Gate features on `canAccess`, not on user type.
- **Two parallel auth systems**: regular users (`AuthService`) and vendors (`VendorAuthService`). `AuthCheckScreen` checks vendor login first, then user login, routing to `/vendor-home`, `/home`, or `/` (landing) accordingly.
- Biometric login: `BiometricService` + `flutter_secure_storage` (`local_auth`).

### Navigation
- All app routes are declared centrally in **`lib/app.dart`** (`MaterialApp.routes`). Most authenticated routes resolve to a single **`ShellScreen`** with a different `initialRoute` — `ShellScreen` hosts the persistent bottom nav, drawer, and top bar and swaps body content by route rather than pushing separate pages.
- **`NavigationService.navigatorKey`** is a global navigator key used for navigation from outside the widget tree (push notifications, share intents).

### App startup (`lib/main.dart`)
`main()` initializes, in order: ShipBook logging → Firebase → FCM background handler + permissions (iOS polls for APNS token) → Hive (`notifications` box) → `NotificationService`. The root widget `ShareHandlerApp` also handles inbound shared PDFs (`receive_sharing_intent`) and deep-links them into `PersonalScheduleScreen`.

### Cross-cutting services
- **Logging**: `ShipBookService` (`lib/services/logging/`) — remote logging; `ApiService` logs every request/response through it. Prefer it over `print` (most `print`s in the codebase are commented out).
- **Push notifications**: `NotificationService` + `flutter_local_notifications` + FCM. Notifications are persisted to Hive so a background isolate can store them (see `_firebaseMessagingBackgroundHandler` in `main.dart`).
- **App updates**: `AppUpdater` (`lib/util/app_updater.dart`) / `in_app_update`, triggered from `App.initState`.

## Conventions & gotchas
- Package imports use the full `package:mea_mobile/...` path (not relative).
- Add new API endpoints as constants in `ApiConstants` and route calls through `ApiService`.
- Note the two near-duplicate directories: **`lib/util/`** (app_updater, ui_helper) and **`lib/utils/`** (asset/icon constants). Both are in use.
- **`patches/`** contains custom `build.gradle` overrides for `qr_code_scanner` and `receive_sharing_intent` (Android 16KB page size / dependency-conflict fixes). If Android builds break after a `flutter pub get`, check these patches are still applied.
- Version/build number lives in `pubspec.yaml` (`version: 1.4.6+46`).
- `qr_code_scanner` is used instead of `mobile_scanner` deliberately (dependency conflicts) — don't swap it back.
