class VoiceText {
  final int id;
  final String sentence;
  final int status;
  final String createdAt;

  VoiceText({
    required this.id,
    required this.sentence,
    required this.status,
    required this.createdAt,
  });

  factory VoiceText.fromJson(Map<String, dynamic> json) {
    return VoiceText(
      id: json['id'] as int,
      sentence: json['sentence'] as String,
      status: json['status'] as int,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sentence': sentence,
      'status': status,
      'created_at': createdAt,
    };
  }
}
