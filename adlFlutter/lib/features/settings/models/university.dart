class University {
  final int id;
  final String universityName;
  final int status;
  final int? stateId;

  University({
    required this.id,
    required this.universityName,
    required this.status,
    this.stateId,
  });

  factory University.fromJson(Map<String, dynamic> json) {
    return University(
      id: json['id'] as int,
      universityName: json['university_name'] as String? ?? '',
      status: json['status'] as int? ?? 0,
      stateId: json['state_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'university_name': universityName,
      'status': status,
      'state_id': stateId,
    };
  }

  static List<University> defaultSeed() {
    return _defaultUniversitySeed
        .map((e) => University.fromJson(e))
        .toList();
  }
}

const List<Map<String, dynamic>> _defaultUniversitySeed = [
  {
    'id': 1,
    'university_name': 'Indian Institute of Technology Kanpur',
    'status': 0,
    'state_id': 23,
  },
  {
    'id': 2,
    'university_name': 'Amity University',
    'status': 0,
    'state_id': 23,
  },
  {
    'id': 3,
    'university_name': 'Banaras Hindu University',
    'status': 0,
    'state_id': 23,
  },
];

