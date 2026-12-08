# Professional live beauty (publish path)

## What you get

- **Android**: ML Kit **selfie segmentation** (true skin mask) + **face landmarks** (slim face, eye enlarge) on the **encoded camera stream** via LiveKit `TrackProcessor` + WebRTC `LocalVideoTrack.addProcessor`.
- **All viewers** see the effect without client overlays.
- **iOS / Web**: soft overlay fallback (same beauty presets, no mesh).

## UI tabs

| Tab | Presets |
|-----|---------|
| **Pro** | Studio, Slim face, Big eyes |
| **Beauty** | Natural+, Glow, Glam, Porcelain, Silky |
| **Color** | Natural, Soft, Warm, Cool, Vintage |

## Upgrade to Banuba (commercial)

For Snap/Instagram-grade mesh, makeup, and LUT packs:

1. `flutter pub add banuba_sdk`
2. Add client token from [Banuba trial](https://www.banuba.com/facear-sdk/face-filters)
3. Replace `LiveBeautyVideoProcessor` init with Banuba `EffectPlayer` pipeline (see `banuba_sdk` docs).

Native hook point: `LiveBeautyService.sync()` in `lib/features/party/live/beauty/`.

## Files

- Dart: `lib/features/party/live/beauty/`
- Android: `android/app/src/main/kotlin/com/fc/adlVoiceChat/beauty/`
