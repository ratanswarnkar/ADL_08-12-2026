class FamilyPostLikeToggleResponse {
  final bool success;
  final String action;

  const FamilyPostLikeToggleResponse({
    required this.success,
    required this.action,
  });

  factory FamilyPostLikeToggleResponse.fromJson(Map<String, dynamic> json) {
    return FamilyPostLikeToggleResponse(
      success: json['success'] as bool? ?? false,
      action: json['action'] as String? ?? '',
    );
  }
}

