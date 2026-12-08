import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/video_sync_event.dart';
import '../models/video_sync_state.dart';
import '../models/youtube_video.dart';

final videoSyncProvider = NotifierProvider<VideoSyncNotifier, VideoSyncState>(
  VideoSyncNotifier.new,
);

class VideoSyncNotifier extends Notifier<VideoSyncState> {
  StreamSubscription? _socketSubscription;
  Timer? _syncTimer;

  @override
  VideoSyncState build() {
    // For now, we'll create a mock socket connection
    // TODO: Integrate with actual socket service
    _startSyncTimer();
    return const VideoSyncState();
  }

  void _startSyncTimer() {
    _syncTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (state.currentVideo != null && state.playerState == VideoPlayerState.playing) {
        // Request sync from admin every 5 seconds when playing
        _requestSync();
      }
    });
  }


  void _handlePlayEvent(VideoSyncEvent event) {
    if (!state.isAdmin) {
      // Calculate network delay and adjust timing
      final networkDelay = DateTime.now().millisecondsSinceEpoch - event.timestamp;
      final adjustedTime = event.currentTime + (networkDelay / 1000.0);

      print('📺 Playing at adjusted time: $adjustedTime (delay: ${networkDelay}ms)');

      state = state.copyWith(
        playerState: VideoPlayerState.playing,
        currentTime: adjustedTime,
        lastActionBy: event.userId,
        lastActionByName: event.userName,
        lastActionTimestamp: event.timestamp,
      );

      // Notify player to play at specific time
      _notifyPlayerPlay(adjustedTime);
    }
  }

  void _handlePauseEvent(VideoSyncEvent event) {
    if (!state.isAdmin) {
      state = state.copyWith(
        playerState: VideoPlayerState.paused,
        currentTime: event.currentTime,
        lastActionBy: event.userId,
        lastActionByName: event.userName,
        lastActionTimestamp: event.timestamp,
      );

      _notifyPlayerPause();
    }
  }

  void _handleSeekEvent(VideoSyncEvent event) {
    if (!state.isAdmin) {
      state = state.copyWith(
        currentTime: event.targetTime,
        lastActionBy: event.userId,
        lastActionByName: event.userName,
        lastActionTimestamp: event.timestamp,
      );

      _notifyPlayerSeek(event.targetTime);
    }
  }

  void _handleLoadVideoEvent(VideoSyncEvent event) {
    if (!state.isAdmin && event.videoId.isNotEmpty) {
      // For now, assume we have access to video metadata
      final video = YouTubeVideo(
        id: event.videoId,
        title: 'Synced Video',
        thumbnailUrl: 'https://img.youtube.com/vi/${event.videoId}/maxresdefault.jpg',
        channelName: 'Unknown',
        duration: const Duration(minutes: 3),
      );

      state = state.copyWith(
        currentVideo: video,
        playerState: VideoPlayerState.cued,
        currentTime: 0.0,
        lastActionBy: event.userId,
        lastActionByName: event.userName,
        lastActionTimestamp: event.timestamp,
      );

      _notifyPlayerLoadVideo(event.videoId);
    }
  }

  void _handleSyncRequest(VideoSyncEvent event) {
    if (state.isAdmin && state.currentVideo != null) {
      // Respond with current sync state
      final syncEvent = VideoSyncEvent.syncResponse(
        videoId: state.currentVideo!.id,
        userId: _getCurrentUserId(),
        userName: _getCurrentUserName(),
        currentTime: state.currentTime,
        playerState: state.playerState.name,
      );

      _sendSyncEvent(syncEvent);
    }
  }

  void _handleSyncResponse(VideoSyncEvent event) {
    if (!state.isAdmin) {
      final expectedTime = event.currentTime;
      final currentTime = state.currentTime;
      final diff = (expectedTime - currentTime).abs();

      // If difference is more than 1 second, resync
      if (diff > 1.0) {
        print('📺 Out of sync! Expected: $expectedTime, Current: $currentTime, Diff: $diff');
        state = state.copyWith(isInSync: false);
        _notifyPlayerSeek(expectedTime);
      } else {
        state = state.copyWith(isInSync: true);
      }
    }
  }

  // Admin control methods
  void playVideo() {
    if (!state.isAdmin || state.currentVideo == null) return;

    final event = VideoSyncEvent.play(
      videoId: state.currentVideo!.id,
      userId: _getCurrentUserId(),
      userName: _getCurrentUserName(),
      currentTime: state.currentTime,
    );

    _sendSyncEvent(event);

    state = state.copyWith(
      playerState: VideoPlayerState.playing,
      lastActionBy: _getCurrentUserId(),
      lastActionByName: _getCurrentUserName(),
      lastActionTimestamp: DateTime.now().millisecondsSinceEpoch,
    );

    _notifyPlayerPlay(state.currentTime);
  }

  void pauseVideo() {
    if (!state.isAdmin || state.currentVideo == null) return;

    final event = VideoSyncEvent.pause(
      videoId: state.currentVideo!.id,
      userId: _getCurrentUserId(),
      userName: _getCurrentUserName(),
      currentTime: state.currentTime,
    );

    _sendSyncEvent(event);

    state = state.copyWith(
      playerState: VideoPlayerState.paused,
      lastActionBy: _getCurrentUserId(),
      lastActionByName: _getCurrentUserName(),
      lastActionTimestamp: DateTime.now().millisecondsSinceEpoch,
    );

    _notifyPlayerPause();
  }

  void seekVideo(double targetTime) {
    if (!state.isAdmin || state.currentVideo == null) return;

    final event = VideoSyncEvent.seek(
      videoId: state.currentVideo!.id,
      userId: _getCurrentUserId(),
      userName: _getCurrentUserName(),
      currentTime: state.currentTime,
      targetTime: targetTime,
    );

    _sendSyncEvent(event);

    state = state.copyWith(
      currentTime: targetTime,
      lastActionBy: _getCurrentUserId(),
      lastActionByName: _getCurrentUserName(),
      lastActionTimestamp: DateTime.now().millisecondsSinceEpoch,
    );

    _notifyPlayerSeek(targetTime);
  }

  void loadVideo(YouTubeVideo video) {
    if (!state.isAdmin) return;

    final event = VideoSyncEvent.loadVideo(
      videoId: video.id,
      userId: _getCurrentUserId(),
      userName: _getCurrentUserName(),
    );

    _sendSyncEvent(event);

    state = state.copyWith(
      currentVideo: video,
      playerState: VideoPlayerState.cued,
      currentTime: 0.0,
      lastActionBy: _getCurrentUserId(),
      lastActionByName: _getCurrentUserName(),
      lastActionTimestamp: DateTime.now().millisecondsSinceEpoch,
    );

    _notifyPlayerLoadVideo(video.id);
  }

  void setAdmin(bool isAdmin) {
    state = state.copyWith(isAdmin: isAdmin);
  }

  void updatePlayerState(String playerEvent, Map<String, dynamic> data) {
    switch (playerEvent) {
      case 'stateChange':
        final playerState = _parsePlayerState(data['state']);
        final currentTime = (data['currentTime'] ?? 0.0).toDouble();
        final duration = (data['duration'] ?? 0.0).toDouble();

        state = state.copyWith(
          playerState: playerState,
          currentTime: currentTime,
          duration: duration,
        );
        break;
      case 'ready':
        final duration = (data['duration'] ?? 0.0).toDouble();
        state = state.copyWith(
          duration: duration,
          playerState: VideoPlayerState.cued,
        );
        break;
      case 'error':
        print('📺 Player error: ${data['errorCode']}');
        break;
    }
  }

  VideoPlayerState _parsePlayerState(String? stateString) {
    switch (stateString) {
      case 'unstarted': return VideoPlayerState.unstarted;
      case 'ended': return VideoPlayerState.ended;
      case 'playing': return VideoPlayerState.playing;
      case 'paused': return VideoPlayerState.paused;
      case 'buffering': return VideoPlayerState.buffering;
      case 'cued': return VideoPlayerState.cued;
      default: return VideoPlayerState.unknown;
    }
  }

  void _sendSyncEvent(VideoSyncEvent event) {
    // TODO: Send via actual socket service
    print('📺 Would send sync event: ${event.type} - ${event.toJson()}');
  }

  void _requestSync() {
    if (state.currentVideo != null) {
      final event = VideoSyncEvent.syncRequest(
        videoId: state.currentVideo!.id,
        userId: _getCurrentUserId(),
        userName: _getCurrentUserName(),
      );
      _sendSyncEvent(event);
    }
  }

  // Placeholder methods - need to be implemented based on your auth system
  String _getCurrentUserId() {
    // TODO: Get from auth provider
    return 'current_user_id';
  }

  String _getCurrentUserName() {
    // TODO: Get from auth provider
    return 'Current User';
  }

  // Player notification methods - to be connected to the actual player widget
  void _notifyPlayerPlay(double time) {
    // TODO: Connect to player widget
    print('📺 Notify player: PLAY at $time');
  }

  void _notifyPlayerPause() {
    // TODO: Connect to player widget
    print('📺 Notify player: PAUSE');
  }

  void _notifyPlayerSeek(double time) {
    // TODO: Connect to player widget
    print('📺 Notify player: SEEK to $time');
  }

  void _notifyPlayerLoadVideo(String videoId) {
    // TODO: Connect to player widget
    print('📺 Notify player: LOAD video $videoId');
  }

  void dispose() {
    _socketSubscription?.cancel();
    _syncTimer?.cancel();
  }
}
