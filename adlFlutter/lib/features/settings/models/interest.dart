class Interest {
  final int id;
  final String interestName;

  Interest({
    required this.id,
    required this.interestName,
  });

  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      id: json['id'] as int,
      interestName: json['interest_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'interest_name': interestName,
    };
  }
}

