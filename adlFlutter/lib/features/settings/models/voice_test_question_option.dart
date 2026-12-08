class VoiceTestQuestionOption {
  final int id;
  final int questionId;
  final String option;
  final int status;
  final String createdAt;

  VoiceTestQuestionOption({
    required this.id,
    required this.questionId,
    required this.option,
    required this.status,
    required this.createdAt,
  });

  factory VoiceTestQuestionOption.fromJson(Map<String, dynamic> json) {
    return VoiceTestQuestionOption(
      id: json['id'] as int,
      questionId: json['question_id'] as int,
      option: json['option'] as String? ?? '',
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'option': option,
      'status': status,
      'created_at': createdAt,
    };
  }
}
