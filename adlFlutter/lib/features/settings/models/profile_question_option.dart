class ProfileQuestionOption {
  final int optionId;
  final String optionText;
  final int sortOrder;

  ProfileQuestionOption({
    required this.optionId,
    required this.optionText,
    required this.sortOrder,
  });

  factory ProfileQuestionOption.fromJson(Map<String, dynamic> json) {
    return ProfileQuestionOption(
      optionId: json['option_id'] as int,
      optionText: json['option_text'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'option_id': optionId,
      'option_text': optionText,
      'sort_order': sortOrder,
    };
  }
}

