import 'package:grandMastii/features/settings/models/voice_test_question.dart';

class VoiceMatchUser {
  final int id;
  final String name;
  final String gender;
  final String avatar;
  final List<VoiceMatchQuestion> questions;

  VoiceMatchUser({
    required this.id,
    required this.name,
    required this.gender,
    required this.avatar,
    required this.questions,
  });

  factory VoiceMatchUser.fromJson(Map<String, dynamic> json) {
    return VoiceMatchUser(
      id: json['id'] as int,
      name: json['name'] as String,
      gender: json['gender'] as String,
      avatar: json['avatar'] as String,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((q) => VoiceMatchQuestion.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'avatar': avatar,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }
}

class VoiceMatchQuestion {
  final int questionId;
  final String question;
  final int questionOptionId;
  final String? voiceUrl;
  final int status;
  final DateTime createdAt;

  VoiceMatchQuestion({
    required this.questionId,
    required this.question,
    required this.questionOptionId,
    this.voiceUrl,
    required this.status,
    required this.createdAt,
  });

  factory VoiceMatchQuestion.fromJson(Map<String, dynamic> json) {
    return VoiceMatchQuestion(
      questionId: json['question_id'] as int,
      question: json['question'] as String,
      questionOptionId: json['question_option_id'] as int,
      voiceUrl: json['voice_url'] as String?,
      status: json['status'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'question': question,
      'question_option_id': questionOptionId,
      'voice_url': voiceUrl,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class VoiceMatchData {
  final VoiceMatchUser? selfProfile;
  final List<VoiceMatchUser> users;

  VoiceMatchData({
    this.selfProfile,
    required this.users,
  });

  factory VoiceMatchData.fromJson(Map<String, dynamic> json) {
    return VoiceMatchData(
      selfProfile: json['selfProfile'] != null
          ? VoiceMatchUser.fromJson(json['selfProfile'] as Map<String, dynamic>)
          : null,
      users: (json['users'] as List<dynamic>?)
              ?.map((u) => VoiceMatchUser.fromJson(u as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selfProfile': selfProfile?.toJson(),
      'users': users.map((u) => u.toJson()).toList(),
    };
  }
}

class VoiceMatchResponse {
  final bool status;
  final String message;
  final VoiceMatchData data;

  VoiceMatchResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory VoiceMatchResponse.fromJson(Map<String, dynamic> json) {
    return VoiceMatchResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: VoiceMatchData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}
