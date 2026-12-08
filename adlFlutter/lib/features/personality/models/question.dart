import 'dart:convert';
import '../../settings/models/personality_test.dart';

class QuestionOption {
  final int id;
  final int questionId;
  final String optionText;
  final int position;
  final String createdAt;

  QuestionOption({
    required this.id,
    required this.questionId,
    required this.optionText,
    required this.position,
    required this.createdAt,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as int,
      questionId: json['question_id'] as int,
      optionText: json['option_text'] as String? ?? '',
      position: json['position'] as int,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'option_text': optionText,
      'position': position,
      'created_at': createdAt,
    };
  }
}

class Question {
  final int id;
  final int testId;
  final String questionText;
  final int position;
  final String createdAt;
  final List<QuestionOption> options;

  Question({
    required this.id,
    required this.testId,
    required this.questionText,
    required this.position,
    required this.createdAt,
    required this.options,
  });

  factory Question.fromJson(Map<String, dynamic> json, {int? testId}) {
    return Question(
      id: json['id'] as int,
      testId: testId ?? json['test_id'] as int? ?? 0,
      questionText: json['question'] as String? ?? json['question_text'] as String? ?? '',
      position: json['sort_order'] as int? ?? json['position'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
          ?.map((option) => QuestionOption.fromJson(option))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'test_id': testId,
      'question_text': questionText,
      'position': position,
      'created_at': createdAt,
      'options': options.map((option) => option.toJson()).toList(),
    };
  }
}

class TestWithQuestions {
  final PersonalityTest test;
  final List<Question> questions;

  TestWithQuestions({
    required this.test,
    required this.questions,
  });

  factory TestWithQuestions.fromJson(Map<String, dynamic> json) {
    final test = PersonalityTest.fromJson(json['test']);
    return TestWithQuestions(
      test: test,
      questions: (json['questions'] as List<dynamic>?)
          ?.map((question) => Question.fromJson(question, testId: test.id))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'test': test.toJson(),
      'questions': questions.map((question) => question.toJson()).toList(),
    };
  }
}

class TestAnswer {
  final int questionId;
  final int optionId;

  TestAnswer({
    required this.questionId,
    required this.optionId,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'option_id': optionId,
    };
  }
}

class TestSubmitRequest {
  final int userId;
  final int testId;
  final List<TestAnswer> answers;

  TestSubmitRequest({
    required this.userId,
    required this.testId,
    required this.answers,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'testId': testId,
      'answers': answers.map((answer) => answer.toJson()).toList(),
    };
  }
}

class TestResult {
  final int totalScore;
  final int maxScore;
  final int percent;

  TestResult({
    required this.totalScore,
    required this.maxScore,
    required this.percent,
  });

  factory TestResult.fromJson(Map<String, dynamic> json) {
    // Handle both direct scores and nested scores structure
    final scores = json.containsKey('scores') ? json['scores'] as Map<String, dynamic> : json;
    return TestResult(
      totalScore: scores['totalScore'] as int,
      maxScore: scores['maxScore'] as int,
      percent: scores['percent'] as int,
    );
  }
}

class TestSubmitResponse {
  final bool success;
  final String message;
  final TestResult? result;

  TestSubmitResponse({
    required this.success,
    required this.message,
    this.result,
  });

  factory TestSubmitResponse.fromJson(Map<String, dynamic> json) {
    return TestSubmitResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      result: json['result'] != null ? TestResult.fromJson(json['result']) : null,
    );
  }
}

class TestResultHistory {
  final int id;
  final int userId;
  final int testId;
  final String? resultLabel;
  final TestResult resultData;
  final String createdAt;
  final String title;
  final String description;
  final String image;

  TestResultHistory({
    required this.id,
    required this.userId,
    required this.testId,
    this.resultLabel,
    required this.resultData,
    required this.createdAt,
    required this.title,
    required this.description,
    required this.image,
  });

  factory TestResultHistory.fromJson(Map<String, dynamic> json) {
    // Parse the result_data JSON string
    final resultDataJson = json['result_data'] as String?;
    final Map<String, dynamic> parsedResultData = resultDataJson != null && resultDataJson.isNotEmpty
        ? (jsonDecode(resultDataJson) as Map<String, dynamic>? ?? {})
        : {};

    return TestResultHistory(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      testId: json['test_id'] as int,
      resultLabel: json['result_label'] as String?,
      resultData: TestResult.fromJson(parsedResultData),
      createdAt: json['created_at'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '',
    );
  }
}

class FinalAnalytics {
  final int finalPercent;
  final int totalTests;
  final int bestPercent;
  final int lowestPercent;
  final int averagePercent;
  final String rating;
  final LastTest? lastTest;
  final String trend;

  FinalAnalytics({
    required this.finalPercent,
    required this.totalTests,
    required this.bestPercent,
    required this.lowestPercent,
    required this.averagePercent,
    required this.rating,
    this.lastTest,
    required this.trend,
  });

  factory FinalAnalytics.fromJson(Map<String, dynamic> json) {
    return FinalAnalytics(
      finalPercent: json['finalPercent'] as int,
      totalTests: json['totalTests'] as int,
      bestPercent: json['bestPercent'] as int,
      lowestPercent: json['lowestPercent'] as int,
      averagePercent: json['averagePercent'] as int,
      rating: json['rating'] as String,
      lastTest: json['lastTest'] != null ? LastTest.fromJson(json['lastTest']) : null,
      trend: json['trend'] as String,
    );
  }
}

class LastTest {
  final int testId;
  final String testTitle;
  final int percent;
  final String date;

  LastTest({
    required this.testId,
    required this.testTitle,
    required this.percent,
    required this.date,
  });

  factory LastTest.fromJson(Map<String, dynamic> json) {
    return LastTest(
      testId: json['testId'] as int,
      testTitle: json['testTitle'] as String,
      percent: json['percent'] as int,
      date: json['date'] as String,
    );
  }
}

class TestResultsResponse {
  final bool status;
  final String message;
  final FinalAnalytics? finalAnalytics;
  final List<TestResultHistory> resultList;

  TestResultsResponse({
    required this.status,
    required this.message,
    this.finalAnalytics,
    required this.resultList,
  });

  factory TestResultsResponse.fromJson(Map<String, dynamic> json) {
    return TestResultsResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      finalAnalytics: json['finalAnalytics'] != null
          ? FinalAnalytics.fromJson(json['finalAnalytics'])
          : null,
      resultList: (json['resultList'] as List<dynamic>?)
          ?.map((result) => TestResultHistory.fromJson(result))
          .toList() ??
          [],
    );
  }
}