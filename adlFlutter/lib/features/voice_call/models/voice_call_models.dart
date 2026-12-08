// Voice Call Models for Flutter App

class VoiceCallRequest {
  final int userId;
  final String filterType; // 'all', 'male', 'female'
  final String? location;
  final String? gender;
  final Map<String, dynamic>? userProfile;
  final DateTime timestamp;

  VoiceCallRequest({
    required this.userId,
    required this.filterType,
    this.location,
    this.gender,
    this.userProfile,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'filter_type': filterType,
      'location': location,
      'gender': gender,
      'user_profile': userProfile,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory VoiceCallRequest.fromJson(Map<String, dynamic> json) {
    return VoiceCallRequest(
      userId: json['user_id'],
      filterType: json['filter_type'],
      location: json['location'],
      gender: json['gender'],
      userProfile: json['user_profile'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class VoiceCallMatch {
  final String? callId;
  final int user1Id;
  final int user2Id;
  final String status; // 'request', 'connected', 'ended'
  final String filterType;
  final VoiceCallUserProfile? user1Profile;
  final VoiceCallUserProfile? user2Profile;
  final DateTime createdAt;

  VoiceCallMatch({
    required this.callId,
    required this.user1Id,
    required this.user2Id,
    required this.status,
    required this.filterType,
    this.user1Profile,
    this.user2Profile,
    required this.createdAt,
  });

  factory VoiceCallMatch.fromJson(Map<String, dynamic> json) {
    return VoiceCallMatch(
      callId: json['call_id'],
      user1Id: json['user1_id'],
      user2Id: json['user2_id'],
      status: json['status'] ?? 'connected', // Default to 'connected' if not provided
      filterType: json['filter_type'] ?? 'all', // Default to 'all' if not provided
      user1Profile: json['user1_profile'] != null
          ? VoiceCallUserProfile.fromJson(json['user1_profile'])
          : null,
      user2Profile: json['user2_profile'] != null
          ? VoiceCallUserProfile.fromJson(json['user2_profile'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(), // Default to now if not provided
    );
  }

  // Get the other user's profile (not the current user)
  VoiceCallUserProfile? getOtherUserProfile(int currentUserId) {
    if (user1Id == currentUserId) return user2Profile;
    if (user2Id == currentUserId) return user1Profile;
    return null;
  }
}

class VoiceCallUserProfile {
  final int id;
  final String name;
  final String? avatarUrl;

  VoiceCallUserProfile({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  factory VoiceCallUserProfile.fromJson(Map<String, dynamic> json) {
    return VoiceCallUserProfile(
      id: json['id'] ?? 0, // Default to 0 if not provided
      name: json['name'] ?? 'Anonymous', // Default to 'Anonymous' if not provided
      avatarUrl: json['avatar_url'],
    );
  }
}

class VoiceCallStatusUpdate {
  final String callId;
  final String status;
  final int? endedByUserId;
  final int? opponentUserId;
  final String? reason;
  final DateTime timestamp;

  VoiceCallStatusUpdate({
    required this.callId,
    required this.status,
    this.endedByUserId,
    this.opponentUserId,
    this.reason,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'call_id': callId,
      'status': status,
      'ended_by_user_id': endedByUserId,
      'opponent_user_id': opponentUserId,
      'reason': reason,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory VoiceCallStatusUpdate.fromJson(Map<String, dynamic> json) {
    return VoiceCallStatusUpdate(
      callId: json['call_id'],
      status: json['status'] ?? 'ended', // Default to 'ended' if not provided
      endedByUserId: json['ended_by_user_id'],
      opponentUserId: json['opponent_user_id'],
      reason: json['reason'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(), // Default to now if not provided
    );
  }
}

// Voice Call State for UI
enum VoiceCallStateStatus {
  idle,           // Not doing anything
  requesting,     // Looking for a match
  waiting,        // Waiting for match response
  matched,        // Found a match, waiting for connection
  connecting,     // Connecting to LiveKit
  connected,      // Call is active (LiveKit connected)
  ended,          // Call ended
  timeout,        // No match found
  error,          // Error occurred
}

class VoiceCallState {
  final VoiceCallStateStatus status;
  final VoiceCallMatch? currentMatch;
  final String? error;
  final Duration? callDuration;
  final DateTime? callStartTime;
  final bool isMicEnabled;
  final bool isSpeakerEnabled;
  final bool isConnecting;      // LiveKit connecting
  final bool isReconnecting;    // LiveKit reconnecting
  final bool permissionsGranted; // Microphone permissions
  final int? remainingTime;     // Call timer countdown (seconds)
  final bool isTimerActive;     // Whether countdown is running
  final bool isLiveKitConnected; // Whether LiveKit is connected (but backend may not be ready yet)

  const VoiceCallState({
    this.status = VoiceCallStateStatus.idle,
    this.currentMatch,
    this.error,
    this.callDuration,
    this.callStartTime,
    this.isMicEnabled = true,
    this.isSpeakerEnabled = true,
    this.isConnecting = false,
    this.isReconnecting = false,
    this.permissionsGranted = false,
    this.remainingTime,
    this.isTimerActive = false,
    this.isLiveKitConnected = false,
  });

  VoiceCallState copyWith({
    VoiceCallStateStatus? status,
    VoiceCallMatch? currentMatch,
    String? error,
    Duration? callDuration,
    DateTime? callStartTime,
    bool? isMicEnabled,
    bool? isSpeakerEnabled,
    bool? isConnecting,
    bool? isReconnecting,
    bool? permissionsGranted,
    int? remainingTime,
    bool? isTimerActive,
    bool? isLiveKitConnected,
  }) {
    return VoiceCallState(
      status: status ?? this.status,
      currentMatch: currentMatch ?? this.currentMatch,
      error: error ?? this.error,
      callDuration: callDuration ?? this.callDuration,
      callStartTime: callStartTime ?? this.callStartTime,
      isMicEnabled: isMicEnabled ?? this.isMicEnabled,
      isSpeakerEnabled: isSpeakerEnabled ?? this.isSpeakerEnabled,
      isConnecting: isConnecting ?? this.isConnecting,
      isReconnecting: isReconnecting ?? this.isReconnecting,
      permissionsGranted: permissionsGranted ?? this.permissionsGranted,
      remainingTime: remainingTime ?? this.remainingTime,
      isTimerActive: isTimerActive ?? this.isTimerActive,
      isLiveKitConnected: isLiveKitConnected ?? this.isLiveKitConnected,
    );
  }

  // Helper getters
  bool get isInCall => status == VoiceCallStateStatus.connected;
  bool get isMatching => status == VoiceCallStateStatus.requesting || status == VoiceCallStateStatus.waiting;
  bool get hasError => status == VoiceCallStateStatus.error && error != null;
  bool get canStartMatching => status == VoiceCallStateStatus.idle || status == VoiceCallStateStatus.timeout || status == VoiceCallStateStatus.error;
  bool get canEndCall => status == VoiceCallStateStatus.connected;

  // Get formatted call duration
  String get formattedDuration {
    if (callDuration == null) return '00:00';
    final minutes = callDuration!.inMinutes.toString().padLeft(2, '0');
    final seconds = (callDuration!.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get formattedRemainingTime {
    if (remainingTime == null) return '--:--';
    final minutes = (remainingTime! ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingTime! % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
