# Live video filters

Color presets for the live camera (natural, soft, warm, cool, vintage).

## How viewers see filters

1. **Socket sync (primary)** — When you pick a filter, the app emits `live_video_filter` to the live room. Every client applies a `ColorFiltered` overlay on that user’s video tile via `LiveFilteredVideoTrackRenderer`.

```json
{
  "liveId": 123,
  "userId": 456,
  "preset": "warm",
  "intensity": 0.65
}
```

Server broadcasts:

```js
socket.on('live_video_filter', (data) => {
  io.to(`live_${data.liveId}`).emit('live_video_filter', data);
});
```

2. **Local preview** — Your own tile uses the same overlay from `liveVideoFilterProvider.local`.

## Client files

- `live_video_filter_sync.dart` — parse socket payload
- `live_video_filter_provider.dart` — `local` + `remoteByUserId`
- `live_filtered_video_track_renderer.dart` — overlay on `VideoTrackRenderer`
- `live_kit_hostLive_screen.dart` — emit on change, listen, stage rendering

## Notes

- New joiners only receive filters after the next emit (or when someone changes preset). To backfill, re-select a filter or have the host toggle once.
- `preset: "none"` or `intensity: 0` clears the remote overlay for that `userId`.
