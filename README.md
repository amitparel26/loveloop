# Love Loop 💗

A Tinder-style dating app in Flutter. It uses the same architecture as `globall_app`: Provider/ChangeNotifier view models, singleton services over `CustomHttpUtils`, `MyRoutes` + `NavigatorUtils`, `ProviderUtils`, flavors through `mainCommon`, the `AppColours` + Tuple text style system, ScreenUtil (430×932) and easy_localization.

## First run

```bash
cd love_loop
flutter pub get
flutter run --flavor dev                                          # local backend
flutter run --flavor dev -t lib/config/flavors/main_mock.dart     # offline demo data, no server
```

## Flavors

| Flavor | App id | Name | API |
|---|---|---|---|
| dev | `com.loveloop.app.dev` | Love Loop Dev | `http://localhost:3000/api/v1` (`10.0.2.2` on the Android emulator) |
| staging | `com.loveloop.app.staging` | Love Loop Staging | `https://loveloop-api.onrender.com/api/v1` (live) |
| prod | `com.loveloop.app` | Love Loop | `https://loveloop-api.onrender.com/api/v1` (live) |

Each flavor is a separate app, so all three can be installed side by side.

**From the IDE:** pick **Dev**, **Staging**, **Prod** or **Demo (offline)** in the run configuration dropdown and press Run. Android Studio reads them from `.idea/runConfigurations/` and VS Code from `.vscode/launch.json`, which also has **Prod (release)**.

```bash
flutter run --flavor staging                 # lib/main.dart picks the flavor from --flavor
flutter run --flavor prod -t lib/config/flavors/main_prod.dart   # same thing, explicit
flutter build appbundle --flavor prod
flutter build ipa --flavor prod
```

- **Dart values** (API URL, Supabase URL and anon key, app name) live in `lib/config/flavors/flavor_values.dart`. Override them at build time with `--dart-define=API_BASE_URL=…`, `SUPABASE_URL` or `SUPABASE_ANON_KEY`. On a real phone, the dev API needs your computer's LAN address: `--dart-define=API_BASE_URL=http://192.168.1.20:3000/api/v1`.
- **Android** (`android/app/build.gradle.kts`): `productFlavors` set the app id suffix, the app name (`resValue app_name`) and `usesCleartextTraffic`, which is on for dev only. Each flavor's Firebase file goes in `android/app/src/<flavor>/google-services.json`.
- **iOS**: build configurations `Debug-/Release-/Profile-<flavor>` and a scheme for each flavor, all created by `ios/scripts/setup_flavors.rb`. After editing its `FLAVORS` list, run `cd ios && ruby scripts/setup_flavors.rb && pod install`. Each flavor's Firebase file goes in `ios/config/<flavor>/GoogleService-Info.plist`, and a build phase copies it into the app.
- Plain `flutter run` with no `--flavor` builds prod ids on iOS and fails on Android. Always pass `--flavor`.

**Env files (optional):** create `.env`, `.env.dev`, `.env.staging` with `APP_KEY=` when you need it, then add them under `assets:` in `pubspec.yaml`. The app runs without them.

**Permissions:** both platforms already declare camera, photos and location, iOS has the `remote-notification` background mode, and dev allows HTTP to your computer.

The **demo** entry point (`main_mock.dart`) runs on in-memory data. Sign in with any phone number and the code `123456`. When adding photos, the "Sample photo (demo)" option is quickest.

## Features

| Area | What's included |
|---|---|
| Auth | Welcome, phone number + SMS code (one flow for new and returning users), resend timer, SMS code autofill, auto login, log out, delete account |
| Onboarding | 7 steps: name, birthday (18+ check), gender, show me, up to 6 photos, interests (max 5), bio |
| Discover | Swipeable card stack (drag or buttons) with LIKE/NOPE/SUPER stamps, tap for next/previous photo, full profile view, rewind, boost, daily like counter, filters |
| Match | "It's a Match!" screen, which also marks matches unlocked with Pay per Match |
| Likes You | Grid that changes by plan: blurred, unlock for ₹50, or fully visible |
| Chats | New matches row, conversations, unread badges, chat screen, unmatch, report |
| Profile | Completion ring, edit photos/bio/interests/job/school/city, plan card, usage stats |
| Settings | Distance, age range, show me, hide profile, plan, log out, delete |
| Location | Settings → Location: add new locations, view saved ones, pick one to see profiles there. Every app open and login starts on current location |

## The 3 plans

All the rules live in **`lib/constants/subscription_constants.dart`**. Change prices and limits there.

| | Free | Premium (₹499/month) | Pay per Match (₹50/match) |
|---|---|---|---|
| Daily likes | 25 | Unlimited | 50 |
| Super Likes per day | 1 | 5 | 1 |
| Rewind | ✗ | ✓ | ✗ |
| Boost | ✗ | 1 per month | ✗ |
| Likes You | Blurred | Visible, free match | Blurred, **₹50 to unlock = instant match** |
| Matches from mutual swipes | Free | Free | Free |

Pay per Match flow: A likes B → B sees a blurred card in Likes You → B taps "Unlock ₹50" → checkout sheet → after payment, `LikesApiService.unlockLike(likeId, transactionId)` runs → A's profile is revealed and the match is created → "It's a Match!".

`SubscriptionProvider` is the single place that answers questions like "can I like / super like / rewind / boost?".

## Folder structure (same as globall_app)

```
lib/
  common/            main_common.dart, widgets/ (buttons, dialog, fields, chips…)
  config/            flavors/, my_routes.dart, styles.dart, text_style_constant.dart
  constants/         app, enum, string, subscription constants
  my_models/         auth, user profile, like, match, chat, subscription, settings
  repository/        urls/api_urls.dart, mock/mock_backend.dart
  service/           auth, profile, discover, likes, match (+ realtime), subscription, payment, location, notifications
  utils/             custom_http_utils, navigator, provider, shared prefs, responsive, validation
  view/              auth, onboarding, dashboard (discover/likes/chats/profile), chat, match, profile, settings, subscription, payment
  view_models/       one ChangeNotifier per feature
assets/translations/en.json
```

## Responsive

- `ScreenUtilInit(designSize: 430×932, minTextAdapt, splitScreenMode)` for all sizes
- `ResponsiveUtils` handles small phones (<360dp), short screens, grid columns (2/3/4) and the swipe card size
- `ResponsiveCenter` caps content width on foldables/tablets so it doesn't stretch
- System font size is clamped to 0.85–1.3× so layouts don't break
- Plans are side by side on wide screens and stacked on phones

## Backend

The API lives in the `love_loop_backend` repo (NestJS + Supabase + Razorpay + FCM). See its README for setup.

**Point the app at it.** Edit `lib/config/flavors/main_<flavor>.dart`, or pass values at run time:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://192.168.1.20:3000/api/v1 \   # real phone → your computer
  --dart-define=SUPABASE_URL=https://xyz.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Dev defaults to `http://localhost:3000/api/v1` (`10.0.2.2` on the Android emulator). The Supabase URL and anon key are only used for live chat. Both are public values. Never put the service-role key in the app.

| Feature | Where |
|---|---|
| Phone + OTP sign-in, token refresh | `service/auth`, `utils/custom_http_utils.dart`. A 401 refreshes the session once and retries the request. If that fails, the app goes back to Welcome |
| Profile + photos | `service/profile/profile_service.dart`. Local and sample photos are uploaded (`POST /me/photos`) before the profile is saved. The server returns signed URLs |
| Current location | `service/location/device_location_service.dart`. Sent to `PUT /me/location` after login, at most every 10 minutes |
| Live chat | `service/match/realtime_chat_service.dart`. Uses Supabase Realtime on `messages`, filtered by RLS to the user's own matches. Messages are still sent through the API |
| Payments | `service/payment/payment_service.dart`: server order → Razorpay Checkout → server verifies the signature and amount |
| Push | `service/notifications/push_service.dart`: FCM token → `POST /me/devices`. Tapping a push opens Chats or Likes |
| Plan limits | Checked by the server (`402`). `SubscriptionProvider` loads the server's daily counters |

**Firebase (push):** run `flutterfire configure`, or add `GoogleService-Info.plist` to `ios/Runner` and `google-services.json` to `android/app`. In Xcode, turn on Push Notifications and Background Modes → Remote notifications, and upload your APNs key in the Firebase console. Until then, push is quietly off and everything else works.

**Store builds:** Apple and Google require their in-app billing for digital features like Premium, so use `in_app_purchase` there and keep Razorpay where the store rules allow it.
