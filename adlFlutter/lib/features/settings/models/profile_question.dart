import 'profile_question_option.dart';

class ProfileQuestion {
  final int questionId;
  final String question;
  final List<ProfileQuestionOption> options;

  ProfileQuestion({
    required this.questionId,
    required this.question,
    required this.options,
  });

  factory ProfileQuestion.fromJson(Map<String, dynamic> json) {
    return ProfileQuestion(
      questionId: json['question_id'] as int,
      question: json['question'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => ProfileQuestionOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'question': question,
      'options': options.map((e) => e.toJson()).toList(),
    };
  }
}

