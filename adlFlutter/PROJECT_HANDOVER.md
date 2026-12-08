# ADL Voice Chat — Quick Project Handover

## Project at a glance

Flutter social voice/video chat app (package name: `grandMastii`). Main areas include authentication, profiles, chat, live/voice rooms, social posts, gifts/store, agencies/families, and games.

## Tech stack and code layout

- Flutter / Dart; dependencies and SDK constraints are in `pubspec.yaml`.
- `lib/features/` contains feature modules; `lib/core/` contains shared app infrastructure; `lib/shared/` contains reusable integrations and widgets.
- State management uses Riverpod and Provider; navigation is configured under `lib/core/routes/`.
- Startup and service initialization are in `lib/main.dart` and `lib/core/utils/app_initialization.dart`.
- API requests use the centralized client under `lib/core/api/`; local persistence is managed under `lib/core/database/`.

## Local development

1. Install the Flutter SDK compatible with the constraint in `pubspec.yaml`.
2. Run `flutter pub get`.
3. Run the app with `flutter run`.
4. The API environment defaults to production. For staging, run with `--dart-define=ENVIRONMENT=dev`; the environment URLs and socket configuration are in `lib/core/api/api_config.dart`.

## Backend

- Production API: `https://api.example.com`
- Staging API: `https://staging-api.example.com`
- REST and socket environment selection is configured in `lib/core/api/api_config.dart`.
- Coordinate backend changes and API contracts with the backend owner before changing client endpoints.

## Third-party services and access

Use the team Google account below to sign in where it has been granted access. Do not put passwords, API secrets, or access tokens in this file, chat messages, or source control; share them through the approved password manager or another secure channel.

| Service | Console / account | Project integration |
| --- | --- | --- |
| Firebase | [Firebase Console](https://console.firebase.google.com/) — Google sign-in: `redacted@example.com` | Firebase initialization and messaging are wired at startup. Platform configuration is in `firebase.json`, `lib/firebase_options.dart`, and the native platform configuration files. |
| LiveKit | [LiveKit Cloud](https://cloud.livekit.io/) — use the team Google account if invited | Room and server configuration: `lib/shared/live_kit/config/livekit_config.dart`; token and room services are in `lib/shared/live_kit/`. Production token generation should be handled by the backend, not by shipping an API secret in the mobile app. |
| Cloudinary | [Cloudinary Console](https://console.cloudinary.com/) — use the team Google account if invited | Credentials are configured in `lib/core/config/cloudinary_config.dart`; uploads are implemented in `lib/core/utils/cloudinary_service.dart`. |

### Web admin access

_Removed from the review package. Hosting/admin credentials are shared only through a secure channel._

## Important credential handover
LiveKit production credentials and the Cloudinary API secret are currently present in client-side configuration files.

