class VipDescription {
  final String title;
  final String content;

  VipDescription({
    required this.title,
    required this.content,
  });

  factory VipDescription.fromJson(Map<String, dynamic> json) {
    return VipDescription(
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
    };
  }
}