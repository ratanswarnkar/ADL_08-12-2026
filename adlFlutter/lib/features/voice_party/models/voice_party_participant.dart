class VoicePartyParticipant {
  final String id;
  final String displayName;
  final bool isLocal;
  final bool isMuted;
  final bool isSpeaking;
  final String? avatarUrl;
  final bool isPlaceholder;
  final bool isLocked;
  final String? giftValue;

  const VoicePartyParticipant({
    required this.id,
    required this.displayName,
    this.isLocal = false,
    this.isMuted = true,
    this.isSpeaking = false,
    this.avatarUrl,
    this.isPlaceholder = false,
    this.isLocked = false,
    this.giftValue,
  });

  factory VoicePartyParticipant.placeholder({
    required String id,
    String displayName = 'Empty Seat',
    bool isLocked = false,
  }) {
    return VoicePartyParticipant(
      id: id,
      displayName: displayName,
      isLocal: false,
      isMuted: true,
      isSpeaking: false,
      avatarUrl: null,
      isPlaceholder: true,
      isLocked: isLocked,
      giftValue: null,
    );
  }

  VoicePartyParticipant copyWith({
    String? id,
    String? displayName,
    bool? isLocal,
    bool? isMuted,
    bool? isSpeaking,
    String? avatarUrl,
    bool? isPlaceholder,
    bool? isLocked,
    String? giftValue,
  }) {
    return VoicePartyParticipant(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isLocal: isLocal ?? this.isLocal,
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isPlaceholder: isPlaceholder ?? this.isPlaceholder,
      isLocked: isLocked ?? this.isLocked,
      giftValue: giftValue ?? this.giftValue,
    );
  }
}
