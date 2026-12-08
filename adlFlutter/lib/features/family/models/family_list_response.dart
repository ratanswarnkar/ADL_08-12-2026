import 'family.dart';

/// Response model for the family-list API endpoint
class FamilyListResponse {
  final bool status;
  final List<Family> data;

  FamilyListResponse({
    required this.status,
    required this.data,
  });

  factory FamilyListResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'] as List<dynamic>? ?? [];
    final data = dataRaw
        .map((e) => Family.fromJson(e as Map<String, dynamic>))
        .toList();

    return FamilyListResponse(
      status: json['status'] as bool? ?? false,
      data: data,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}
