import 'voice_test_question_option.dart';

class VoiceTestQuestion {
  final int id;
  final String question;
  final int status;
  final String createdAt;
  final List<VoiceTestQuestionOption> options;

  VoiceTestQuestion({
    required this.id,
    required this.question,
    required this.status,
    required this.createdAt,
    List<VoiceTestQuestionOption>? options,
  }) : options = options ?? [];

  factory VoiceTestQuestion.fromJson(Map<String, dynamic> json) {
    return VoiceTestQuestion(
      id: json['id'] as int,
      question: json['question'] as String? ?? '',
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => VoiceTestQuestionOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'status': status,
      'created_at': createdAt,
      'options': options.map((e) => e.toJson()).toList(),
    };
  }
}
