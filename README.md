# ADL Voice Chat — Technical Review Package (08-12-2026)

> **This package is provided for technical review and development progress assessment. Complete runnable source code, Android build components, private credentials and production deployment materials are outside the scope of this distribution.**

## Contents

| Item | Description |
|---|---|
| `adl/` | Node.js / Express backend — selected source (routes, controllers, models, services, helpers, middleware, views, public assets, migrations scripts, tests) |
| `adlAdmin/` | Admin panel (Express + EJS) — selected source, views and assets |
| `adlFlutter/` | Flutter application — `lib/` (selected), `assets/`, `effects/`, `test/`, `docs/`, project documentation, `pubspec.yaml` / `pubspec.lock` |
| `README.md` | This file |

Included: **2448 files** copied as independent files (no links). Sanitized `.env.example` files (placeholder values only) were added to `adl/`, `adlAdmin/` and `adlFlutter/`; sanitized `firebase-service-account.example.json` files replace two removed key files in `adlAdmin/src/`.

## What this package is not

- Not a runnable or buildable distribution. The Android build module, platform runners, signing materials, private build configuration and proprietary core implementations are excluded, so **the current APK cannot be generated from this package**.
- Contains no compiled APKs, no database dumps or records, no git history and no credentials.

## Proprietary implementations excluded (not approved for handover)

Folder structure is preserved; the files below are omitted. UI screens and widgets that only reference these components are included.

### Voice / real-time communication core (74 files)

```
adl/app3.js
adl/controllers/API/roomController.js
adl/models/roomModel.js
adl/public/call-test.html
adl/public/test-group-call.html
adl/socket/handlers/cardGameSocket.js
adl/socket/handlers/greedyGameSocket.js
adl/socket/roomPresence.js
adl/socket/socket.js
adlFlutter/lib/core/api/services/socket_service.dart
adlFlutter/lib/core/services/voice_session_service.dart
adlFlutter/lib/features/home/view/home_content.dart
adlFlutter/lib/features/home/view/livekit_one_to_one.dart
adlFlutter/lib/features/home/view/video_chat_screen.dart
adlFlutter/lib/features/home/view_model/live_kit_video_viewmodel.dart
adlFlutter/lib/features/my_agency/view/remote_video_chat_screen.dart
adlFlutter/lib/features/party/live/banuba/banuba_beauty_presets.dart
adlFlutter/lib/features/party/live/banuba/banuba_live_integration.dart
adlFlutter/lib/features/party/live/banuba/banuba_live_preview.dart
adlFlutter/lib/features/party/live/banuba/banuba_live_service.dart
adlFlutter/lib/features/party/live/beauty/live_beauty_config.dart
adlFlutter/lib/features/party/live/beauty/live_beauty_platform.dart
adlFlutter/lib/features/party/live/beauty/live_beauty_service.dart
adlFlutter/lib/features/party/live/beauty/live_beauty_video_processor.dart
adlFlutter/lib/features/party/live/filters/live_beauty_effect.dart
adlFlutter/lib/features/party/live/filters/live_filtered_video_track_renderer.dart
adlFlutter/lib/features/party/live/filters/live_video_filter_catalog.dart
adlFlutter/lib/features/party/live/filters/live_video_filter_models.dart
adlFlutter/lib/features/party/live/filters/live_video_filter_provider.dart
adlFlutter/lib/features/party/live/filters/live_video_filter_sheet.dart
adlFlutter/lib/features/party/live/filters/live_video_filter_sync.dart
adlFlutter/lib/features/party/live/filters/live_video_filters.dart
adlFlutter/lib/features/party/live/live_screen.dart
adlFlutter/lib/features/party/live/zego/zego_live_tab_screen.dart
adlFlutter/lib/features/party/live/zego/zego_pk_media_bridge.dart
adlFlutter/lib/features/party/view/live_kit_hostLive_screen.dart
adlFlutter/lib/features/voice_call/providers/voice_call_provider.dart
adlFlutter/lib/features/voice_party/providers/audio_sharing_provider.dart
adlFlutter/lib/features/voice_party/providers/bank_account_provider.dart
adlFlutter/lib/features/voice_party/providers/gift_effect_preference_provider.dart
adlFlutter/lib/features/voice_party/providers/lucky_gift_animation_provider.dart
adlFlutter/lib/features/voice_party/providers/room_minimize_provider.dart
adlFlutter/lib/features/voice_party/providers/room_music_provider.dart
adlFlutter/lib/features/voice_party/providers/room_session_coordinator.dart
adlFlutter/lib/features/voice_party/providers/room_socket_provider.dart
adlFlutter/lib/features/voice_party/providers/room_video_provider.dart
adlFlutter/lib/features/voice_party/providers/speed_mode_preference_provider.dart
adlFlutter/lib/features/voice_party/providers/super_beans_provider.dart
adlFlutter/lib/features/voice_party/providers/voice_party_call_provider.dart
adlFlutter/lib/features/voice_party/services/audio_validation_service.dart
adlFlutter/lib/features/voice_party/services/combo_gift_service.dart
adlFlutter/lib/features/voice_party/services/device_audio_service.dart
adlFlutter/lib/features/voice_party/services/room_socket_service.dart
adlFlutter/lib/features/voice_party/services/room_theme_service.dart
adlFlutter/lib/shared/live_kit/config/livekit_config.dart
adlFlutter/lib/shared/live_kit/entry_screen.dart
adlFlutter/lib/shared/live_kit/screen/livekit_group_voice_screen.dart
adlFlutter/lib/shared/live_kit/services/livekit/README.md
adlFlutter/lib/shared/live_kit/services/livekit/livekit_service.dart
adlFlutter/lib/shared/live_kit/services/livekit/livekit_token_generator.dart
adlFlutter/lib/shared/live_kit/services/livekit/livekit_token_service.dart
adlFlutter/lib/shared/zego_live/README.md
adlFlutter/lib/shared/zego_live/config/zego_live_config.dart
adlFlutter/lib/shared/zego_live/models/zego_live_models.dart
adlFlutter/lib/shared/zego_live/providers/zego_live_session_provider.dart
adlFlutter/lib/shared/zego_live/screen/zego_host_live_screen.dart
adlFlutter/lib/shared/zego_live/services/zego_beauty_plugin_service.dart
adlFlutter/lib/shared/zego_live/services/zego_engine_manager.dart
adlFlutter/lib/shared/zego_live/services/zego_live_media_service.dart
adlFlutter/lib/shared/zego_live/services/zego_mixer_service.dart
adlFlutter/lib/shared/zego_live/services/zego_token_service.dart
adlFlutter/lib/shared/zego_live/utils/zego_stream_ids.dart
adlFlutter/lib/shared/zego_live/widgets/zego_live_stage.dart
adlFlutter/lib/shared/zego_live/widgets/zego_texture_view.dart
```

### Wallet and payments (21 files)

```
adl/config/paypal.js
adl/controllers/API/BankController.js
adl/controllers/API/DiamondController.js
adl/controllers/API/WithdrawalController.js
adl/controllers/paypalController.js
adl/models/UserWalletModel.js
adl/models/WithdrawalModel.js
adl/models/ludoGames/walletModel.js
adl/services/games/gameWalletService.js
adl/services/paypalService.js
adl/services/walletService.js
adlAdmin/src/controllers/admin/diamond.controller.js
adlAdmin/src/controllers/admin/withdrawals.controller.js
adlAdmin/src/controllers/agency/coinSales.controller.js
adlFlutter/lib/features/e-commerce/cart/view/payments_page.dart
adlFlutter/lib/features/e-commerce/wallet/view/myWallets.dart
adlFlutter/lib/features/game/ludo_game/helper/ludo_wallet_guard.dart
adlFlutter/lib/features/settings/data_source/diamond_purchase_remote_data_source.dart
adlFlutter/lib/features/settings/data_source/gold_purchase_remote_data_source.dart
adlFlutter/lib/features/settings/data_source/wallet_history_data_source.dart
adlFlutter/lib/features/settings/data_source/wallet_local_data_source.dart
```

## Other exclusions

| Category | Entries | Description |
|---|---|---|
| android-build-module | 1 | Flutter Android build module (`adlFlutter/android/`): Gradle project, manifests, native Kotlin, signing configuration |
| backup-copies | 4 | Backup copies of source files (`*_bkup.*`) and OS metadata |
| build-cache | 2 | Build outputs and caches (`build/`, `.dart_tool/`) |
| credentials-doc | 1 | Test credentials document |
| database-data | 7 | SQL dumps and schema/data exports |
| dependencies | 2 | Installed dependencies (`node_modules/`); reinstallable from manifests |
| env-secrets | 6 | Real environment files (`.env`, `.env.local`, original `.env.example`) |
| firebase-private | 2 | Firebase service-account private key and platform Firebase configuration |
| flutter-tooling | 4 | Flutter/Firebase tooling metadata (`firebase.json`, `.metadata`, plugin dependency cache, devtools options) |
| git-history | 3 | Git history (`.git/`) |
| ide-local-config | 2 | Local IDE/run configuration (`.vscode/`, `.run/`) |
| platform-runner | 5 | Flutter platform runner folders (`ios/`, `macos/`, `linux/`, `windows/`, `web/`) |
| server-config | 7 | Web-server configuration (`.htaccess`, `.user.ini`, `.well-known/`) |
| signing-material | 1 | Signing keys and certificates (JKS/keystore, `key.properties`, `.pem`) |

Excluded paths (non-proprietary):

```
[android-build-module] adlFlutter/android/
[backup-copies] adl/controllers/API/AuthController_bkup.js
[backup-copies] adl/services/otpService_bkup.js
[backup-copies] adlAdmin/.DS_Store
[backup-copies] adlAdmin/src/config/serviceAccountKey.json.bak
[build-cache] adlFlutter/.dart_tool/
[build-cache] adlFlutter/build/
[credentials-doc] adlAdmin/TEST_CREDENTIALS.md
[database-data] adl/adl_voice_chat_latest_db.sql
[database-data] adl/dbschema.sql
[database-data] adl/migrations/20261023_live_gaming_schema.sql
[database-data] adl/migrations/20261112_baishun_gaming_schema.sql
[database-data] adl/migrations/agency_schema_extensions.sql
[database-data] adl/<database-name>.sql
[database-data] adlFlutter/backend_migration_sequence.sql
[dependencies] adl/node_modules/
[dependencies] adlAdmin/node_modules/
[env-secrets] adl/.env
[env-secrets] adl/.env.local
[env-secrets] adlAdmin/.env
[env-secrets] adlAdmin/.env.local
[env-secrets] adlFlutter/.env
[env-secrets] adlFlutter/.env.example
[firebase-private] adl/config/serviceAccountKey.json
[firebase-private] adlAdmin/src/config/serviceAccountKey.json
[flutter-tooling] adlFlutter/.flutter-plugins-dependencies
[flutter-tooling] adlFlutter/.metadata
[flutter-tooling] adlFlutter/devtools_options.yaml
[flutter-tooling] adlFlutter/firebase.json
[git-history] adl/.git/
[git-history] adlAdmin/.git/
[git-history] adlFlutter/.git/
[ide-local-config] adlFlutter/.run/
[ide-local-config] adlFlutter/.vscode/
[platform-runner] adlFlutter/ios/
[platform-runner] adlFlutter/linux/
[platform-runner] adlFlutter/macos/
[platform-runner] adlFlutter/web/
[platform-runner] adlFlutter/windows/
[server-config] adl/.htaccess
[server-config] adl/.user.ini
[server-config] adl/.well-known/
[server-config] adlAdmin/.htaccess
[server-config] adlAdmin/.well-known/
[server-config] adlAdmin/src/.htaccess
[server-config] adlAdmin/src/.well-known/
[signing-material] adlFlutter/certificate.pem
```

## Sanitization applied to included files

Values were replaced with placeholders such as `<REDACTED_…>`, `https://api.example.com`, `https://staging-api.example.com`, `redacted@example.com`, `+91XXXXXXXXXX`. No original values are reproduced here.

| File | Change |
|---|---|
| `adlAdmin/src/config/firebase-service-account.json` | removed (Firebase service-account private key); sanitized .example.json added |
| `adlAdmin/src/services/firebase-service-account.json` | removed (Firebase service-account private key); sanitized .example.json added |
| `adl/public/activeuser.html` | production-api-host x1 |
| `adl/public/assets/img/flags/readme.txt` | personal-email x2 |
| `adl/services/whatsappOtp/providers/pchatProvider.js` | env-secret-value, whatsapp-gateway-host x1 |
| `adl/tests/baishun.test.js` | third-party-game-test-keys x2 |
| `adlAdmin/src/controllers/admin/users.controller.js` | env-secret-value |
| `adlFlutter/PROJECT_HANDOVER.md` | env-secret-value, personal-email x1 |
| `adlFlutter/lib/core/api/api_config.dart` | env-secret-value, private-lan-ip x1 |
| `adlFlutter/lib/core/api/models/app_config.dart` | phone-number x1 |
| `adlFlutter/lib/core/config/cloudinary_config.dart` | env-secret-value |
| `adlFlutter/lib/features/e-commerce/you/view/ecom_you.dart` | phone-number x1 |
| `adlFlutter/lib/features/game/ludo_game/online/service/agora_service.dart` | agora-app-id x1 |
| `adlFlutter/lib/features/start_up/view/feedback_screen.dart` | personal-email x1 |
| `adlFlutter/lib/firebase_options.dart` | firebase-apiKey x5, firebase-appId x5, firebase-authDomain x2, firebase-iosBundleId x2, firebase-iosClientId x2, firebase-measurementId x2, firebase-messagingSenderId x5, firebase-projectId x5, firebase-storageBucket x5 |
| `adlFlutter/PROJECT_HANDOVER.md` | staging-host x1, web-admin-credentials-section x1 |
| `adl/public/ludo-test.html` | staging-host x1 |
| `adl/public/pktest.html` | staging-host x1 |
| `adl/public/test-live.html` | staging-host x1 |
| `adl/public/testchess.html` | staging-host x1 |
| `adlFlutter/lib/core/api/api_config.dart` | staging-host x1 |
| `adlFlutter/lib/features/party/repository/create_live_rooms_repo.dart` | staging-host x1 |
| `adlFlutter/lib/features/e-commerce/cart/view/address_map_picker.dart` | google-maps-api-key x1 |

Remaining non-secret identifiers intentionally kept: product/brand names and the public Cloudinary cloud name that appears in public media URLs (API key and secret removed).

## Verification performed

- Every included file was checked against the literal values of all original environment secrets, the Firebase service-account key and signing properties — no matches remain.
- Pattern scans for private keys, Google API keys, JWTs, connection strings, private IP addresses, personal e-mail addresses and phone numbers.
- No `.env`, `.sql`, `.jks`, `.keystore`, `.pem`, `key.properties`, `google-services.json`, `.apk` or symbolic links are present.

## Notes for reviewers

- Recent work (late Nov – 7 Dec 2026) exists in the working trees and was not yet committed to git at the time of packaging.


