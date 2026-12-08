# YouTube Player Feature

A comprehensive YouTube video player component for Flutter with full controls, playlist management, and fullscreen support.

## Features

- ✅ **Full Video Controls**: Play/Pause, Next/Previous, Volume control, Seek bar
- ✅ **Playlist Management**: Create and manage video playlists with shuffle/repeat
- ✅ **Fullscreen Support**: Portrait, landscape, and fullscreen modes
- ✅ **Embedded Player**: Compact player widget for integration into existing screens
- ✅ **State Management**: Riverpod-based state management
- ✅ **Customizable UI**: Configurable player appearance and controls

## Installation

The YouTube player uses the `youtube_player_flutter` package. Make sure it's added to your `pubspec.yaml`:

```yaml
dependencies:
  youtube_player_flutter: ^8.1.2
```

Run `flutter pub get` to install dependencies.

## Quick Start

### 1. Import the package

```dart
import 'package:grandMastii/features/youtube_player/youtube_player.dart';
```

### 2. Create a playlist

```dart
final playlist = YouTubePlaylist(
  id: 'my_playlist',
  name: 'My Videos',
  videos: [
    YouTubeVideo(
      id: 'dQw4w9WgXcQ',
      title: 'Never Gonna Give You Up',
      thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
      channelName: 'Rick Astley',
      duration: const Duration(minutes: 3, seconds: 33),
    ),
  ],
);
```

### 3. Use the player

```dart
// Full screen player
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => YouTubePlayerScreen(
      initialPlaylist: playlist,
      config: const YouTubePlayerConfig(autoPlay: true),
    ),
  ),
);

// Embedded player
YouTubePlayerEmbedded(
  playlist: playlist,
  width: 300,
  height: 200,
)
```

## Components

### YouTubePlayerScreen
Full-screen YouTube player with complete controls.

```dart
YouTubePlayerScreen(
  initialPlaylist: playlist,
  config: YouTubePlayerConfig(
    autoPlay: true,
    showControls: true,
    showFullscreenButton: true,
    initialMode: YouTubePlayerMode.portrait,
  ),
  onClose: () => Navigator.pop(context),
)
```

### YouTubePlayerEmbedded
Compact embedded player for use within other screens.

```dart
YouTubePlayerEmbedded(
  playlist: playlist,
  width: double.infinity,
  height: 200,
  borderRadius: BorderRadius.circular(12),
  onClose: () => print('Player closed'),
)
```

### YouTubePlayerOverlay
Overlay component that handles fullscreen transitions.

```dart
YouTubeFullscreenOverlay(
  config: YouTubePlayerConfig(),
  child: YourExistingWidget(),
)
```

### YouTubePlaylistManager
Playlist management interface.

```dart
showModalBottomSheet(
  context: context,
  builder: (_) => const YouTubePlaylistManager(),
);
```

## Configuration

### YouTubePlayerConfig

```dart
const YouTubePlayerConfig(
  autoPlay: true,                    // Auto-play videos
  mute: false,                       // Start muted
  showControls: true,                // Show player controls
  showFullscreenButton: true,        // Show fullscreen toggle
  enableCaption: false,              // Enable captions
  initialMode: YouTubePlayerMode.portrait,  // Initial orientation
  initialQuality: YouTubePlayerQuality.auto, // Video quality
  progressBarColor: Colors.red,      // Progress bar color
  enableDragSeek: true,              // Allow seeking by dragging
  showVideoProgressIndicator: true,  // Show progress indicator
  startAt: Duration(seconds: 30),    // Start at specific time
)
```

## State Management

The player uses Riverpod for state management. Access the player state:

```dart
final playerState = ref.watch(youtubePlayerStateProvider);

// Check if playing
bool isPlaying = playerState.isPlaying;

// Get current video
YouTubeVideo? currentVideo = playerState.currentPlaylist?.currentVideo;

// Control playback
ref.read(youtubePlayerStateProvider.notifier).play();
ref.read(youtubePlayerStateProvider.notifier).pause();
ref.read(youtubePlayerStateProvider.notifier).nextVideo();
```

## Voice Party Integration

The YouTube player is integrated into the voice party feature. A floating action button allows users to open the YouTube player overlay.

```dart
// In voice_party_screen.dart
const YouTubePlayerOverlay(),
```

## Examples

See `youtube_player_demo.dart` for complete usage examples including:

- Basic player screen
- Embedded player widget
- Full-featured player with custom controls
- Integration patterns

## API Reference

### YouTubeVideo
Represents a YouTube video with metadata.

### YouTubePlaylist
Manages a collection of videos with playback controls.

### YouTubePlayerConfig
Configuration options for the player.

### YouTubePlayerState
Current player state and metadata.

### YouTubePlayerControllerNotifier
Controller for YouTube player operations.

### YouTubePlayerStateNotifier
State management for player state.

## Troubleshooting

### Common Issues

1. **Video not loading**: Check internet connection and video ID validity
2. **Controls not showing**: Ensure `showControls: true` in config
3. **Fullscreen not working**: Check orientation permissions in AndroidManifest.xml

### Permissions

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## Contributing

The YouTube player feature is designed to be extensible. Add new features by:

1. Extending the models in the `models/` directory
2. Adding new providers in the `providers/` directory
3. Creating new widgets in the `widgets/` directory
4. Updating the main export file

## License

This feature is part of the A Chat application.
