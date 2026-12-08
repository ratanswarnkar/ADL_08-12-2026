enum VideoSyncEventType {
  play,
  pause,
  seek,
  loadVideo,
  syncRequest,
  syncResponse,
}

class VideoSyncEvent {
  final VideoSyncEventType type;
  final String videoId;
  final String userId;
  final String userName;
  final double currentTime;
  final double targetTime;
  final int timestamp;
  final Map<String, dynamic>? metadata;

  VideoSyncEvent({
    required this.type,
    required this.videoId,
    required this.userId,
    required this.userName,
    this.currentTime = 0.0,
    this.targetTime = 0.0,
    int? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  factory VideoSyncEvent.play({
    required String videoId,
    required String userId,
    required String userName,
    required double currentTime,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.play,
      videoId: videoId,
      userId: userId,
      userName: userName,
      currentTime: currentTime,
    );
  }

  factory VideoSyncEvent.pause({
    required String videoId,
    required String userId,
    required String userName,
    required double currentTime,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.pause,
      videoId: videoId,
      userId: userId,
      userName: userName,
      currentTime: currentTime,
    );
  }

  factory VideoSyncEvent.seek({
    required String videoId,
    required String userId,
    required String userName,
    required double currentTime,
    required double targetTime,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.seek,
      videoId: videoId,
      userId: userId,
      userName: userName,
      currentTime: currentTime,
      targetTime: targetTime,
    );
  }

  factory VideoSyncEvent.loadVideo({
    required String videoId,
    required String userId,
    required String userName,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.loadVideo,
      videoId: videoId,
      userId: userId,
      userName: userName,
    );
  }

  factory VideoSyncEvent.syncRequest({
    required String videoId,
    required String userId,
    required String userName,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.syncRequest,
      videoId: videoId,
      userId: userId,
      userName: userName,
    );
  }

  factory VideoSyncEvent.syncResponse({
    required String videoId,
    required String userId,
    required String userName,
    required double currentTime,
    String? playerState,
  }) {
    return VideoSyncEvent(
      type: VideoSyncEventType.syncResponse,
      videoId: videoId,
      userId: userId,
      userName: userName,
      currentTime: currentTime,
      metadata: {'playerState': playerState},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'videoId': videoId,
      'userId': userId,
      'userName': userName,
      'currentTime': currentTime,
      'targetTime': targetTime,
      'timestamp': timestamp,
      'metadata': metadata,
    };
  }

  factory VideoSyncEvent.fromJson(Map<String, dynamic> json) {
    return VideoSyncEvent(
      type: VideoSyncEventType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => VideoSyncEventType.play,
      ),
      videoId: json['videoId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      currentTime: (json['currentTime'] ?? 0.0).toDouble(),
      targetTime: (json['targetTime'] ?? 0.0).toDouble(),
      timestamp: json['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      metadata: json['metadata'],
    );
  }

  @override
  List<Object?> get props => [
        type,
        videoId,
        userId,
        userName,
        currentTime,
        targetTime,
        timestamp,
        metadata,
      ];

  @override
  String toString() {
    return 'VideoSyncEvent(type: ${type.name}, videoId: $videoId, userId: $userId, currentTime: $currentTime, targetTime: $targetTime)';
  }
}
