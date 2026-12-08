import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class AudioPlayerState {
  const AudioPlayerState({
    this.isPlaying = false,
    this.isLoading = false,
    this.isBuffering = false,
    this.hasCompleted = false,
    this.isLooping = false,
    this.playbackSpeed = 1.0,
    this.volume = 1.0,
    this.position = Duration.zero,
    this.duration,
    this.currentAudioUrl,
    this.currentFilePath,
    this.title,
    this.artist,
    this.errorMessage,
    this.currentMusicId,
    this.currentRoomMusicId,
    // Synchronization fields
    this.isAdmin = false,
    this.isInSync = true,
    this.networkDelayMs = 0.0,
    this.lastActionBy,
    this.lastActionByName,
    this.lastActionTimestamp,
    this.youtubeController,
  });

  final bool isPlaying;
  final bool isLoading;
  final bool isBuffering;
  final bool hasCompleted;
  final bool isLooping;
  final double playbackSpeed;
  final double volume;
  final Duration position;
  final Duration? duration;
  final String? currentAudioUrl;
  final String? currentFilePath;
  final String? title;
  final String? artist;
  final String? errorMessage;
  final int? currentMusicId;
  final int? currentRoomMusicId; // Room music record ID from backend
  // Synchronization fields
  final bool isAdmin;
  final bool isInSync;
  final double networkDelayMs;
  final int? lastActionBy;
  final String? lastActionByName;
  final int? lastActionTimestamp;
  final YoutubePlayerController? youtubeController;

  AudioPlayerState copyWith({
    bool? isPlaying,
    bool? isLoading,
    bool? isBuffering,
    bool? hasCompleted,
    bool? isLooping,
    double? playbackSpeed,
    double? volume,
    Duration? position,
    Duration? duration,
    String? currentAudioUrl,
    String? currentFilePath,
    String? title,
    String? artist,
    String? errorMessage,
    int? currentMusicId,
    int? currentRoomMusicId,
    bool? isAdmin,
    bool? isInSync,
    double? networkDelayMs,
    int? lastActionBy,
    String? lastActionByName,
    int? lastActionTimestamp,
    YoutubePlayerController? youtubeController,
    bool clearYoutubeController = false,
  }) {
    return AudioPlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      isBuffering: isBuffering ?? this.isBuffering,
      hasCompleted: hasCompleted ?? this.hasCompleted,
      isLooping: isLooping ?? this.isLooping,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      volume: volume ?? this.volume,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentAudioUrl: currentAudioUrl ?? this.currentAudioUrl,
      currentFilePath: currentFilePath ?? this.currentFilePath,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      errorMessage: errorMessage ?? this.errorMessage,
      currentMusicId: currentMusicId ?? this.currentMusicId,
      currentRoomMusicId: currentRoomMusicId ?? this.currentRoomMusicId,
      isAdmin: isAdmin ?? this.isAdmin,
      isInSync: isInSync ?? this.isInSync,
      networkDelayMs: networkDelayMs ?? this.networkDelayMs,
      lastActionBy: lastActionBy ?? this.lastActionBy,
      lastActionByName: lastActionByName ?? this.lastActionByName,
      lastActionTimestamp: lastActionTimestamp ?? this.lastActionTimestamp,
      youtubeController: clearYoutubeController
          ? null
          : (youtubeController ?? this.youtubeController),
    );
  }

  factory AudioPlayerState.initial() => const AudioPlayerState();

  /// Returns a copy of this state with media cleared (no current track, player hidden).
  /// Preserves volume, isAdmin, and other non-media fields.
  AudioPlayerState clearedMedia() {
    return AudioPlayerState(
      isPlaying: false,
      isLoading: false,
      isBuffering: false,
      hasCompleted: false,
      playbackSpeed: playbackSpeed,
      volume: volume,
      position: Duration.zero,
      duration: null,
      currentAudioUrl: null,
      currentFilePath: null,
      title: null,
      artist: null,
      errorMessage: null,
      currentMusicId: null,
      currentRoomMusicId: null,
      isAdmin: isAdmin,
      isInSync: isInSync,
      networkDelayMs: networkDelayMs,
      lastActionBy: lastActionBy,
      lastActionByName: lastActionByName,
      lastActionTimestamp: lastActionTimestamp,
      youtubeController: null,
    );
  }
}

// Model for current room music state from backend
class CurrentRoomMusic {
  final dynamic id;
  final dynamic roomId;
  final dynamic mediaType;
  final dynamic mediaUrl;
  final dynamic isPlaying;
  final dynamic currentTime;
  final dynamic duration;
  final dynamic lastAction;
  final dynamic actionUserId;
  final dynamic hostUserId;
  final dynamic createdAt;
  final dynamic updatedAt;
  final dynamic musicUrl;
  final dynamic musicId;
  final dynamic title;

  const CurrentRoomMusic({
    required this.id,
    required this.roomId,
    required this.mediaType,
    required this.mediaUrl,
    required this.isPlaying,
    required this.currentTime,
    required this.duration,
    required this.lastAction,
    required this.actionUserId,
    required this.hostUserId,
    required this.createdAt,
    required this.updatedAt,
    this.musicUrl,
    this.musicId,
    this.title,
  });

  factory CurrentRoomMusic.cleared() {
    final now = DateTime.now();
    return CurrentRoomMusic(
      id: 0,
      roomId: '',
      mediaType: 'audio',
      mediaUrl: '',
      isPlaying: 0,
      currentTime: 0,
      duration: 0,
      lastAction: 'clear',
      actionUserId: 0,
      hostUserId: 0,
      createdAt: now,
      updatedAt: now,
      musicUrl: null,
      musicId: null,
      title: null,
    );
  }

  factory CurrentRoomMusic.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String && value.trim().isNotEmpty) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return CurrentRoomMusic(
      id: json['id'] ?? 0,
      roomId: (json['room_id'] ?? json['roomId'] ?? '').toString(),
      mediaType: json['media_type'] ?? json['mediaType'],
      mediaUrl: json['media_url'] ?? json['mediaUrl'] ?? '',
      isPlaying: _asInt(json['is_playing'] ?? json['isPlaying']),
      currentTime: _asInt(json['current_times'] ?? json['currentTime']),
      duration: _asInt(json['duration']),
      lastAction: json['last_action'] ?? json['lastAction'],
      actionUserId: json['action_user_id'] ?? json['actionUserId'] ?? 0,
      hostUserId: json['host_user_id'] ?? json['hostUserId'],
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: parseDate(json['updated_at'] ?? json['updatedAt']),
      musicUrl: (json['music_url'] ?? json['musicUrl'])?.toString(),
      musicId: json['music_id'] ?? json['musicId'],
      title: json['title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'media_type': mediaType,
      'media_url': mediaUrl,
      'is_playing': isPlaying,
      'current_times': currentTime,
      'duration': duration,
      'last_action': lastAction,
      'action_user_id': actionUserId,
      'host_user_id': hostUserId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'music_url': musicUrl,
      'music_id': musicId,
      'title': title,
    };
  }

  /// Playlist track id from backend (`music_id`, or numeric `media_url` fallback).
  int? get resolvedTrackId {
    final raw = musicId ?? mediaUrl;
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  String? get trackTitle {
    if (title is String) {
      final value = (title as String).trim();
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  int get currentTimeSeconds => _asInt(currentTime);
  int get durationSeconds => _asInt(duration);

  bool get isCurrentlyPlaying {
    final v = isPlaying;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final n = v.trim().toLowerCase();
      return n == '1' || n == 'true';
    }
    return false;
  }

  Duration get currentPosition => Duration(seconds: currentTimeSeconds);
  Duration get totalDuration => Duration(seconds: durationSeconds);
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}
