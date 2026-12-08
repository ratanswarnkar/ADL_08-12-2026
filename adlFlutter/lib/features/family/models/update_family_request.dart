/// Request model for Family Update API
/// Endpoint: family-update/{familyId}
/// Body format: owner_id, name, logo, description, type
/// type: 'private' | 'public'
class UpdateFamilyRequest {
  final int familyId;
  final int ownerId;
  final String name;
  final String? logo;
  final String description; // family tag value
  final String type; // 'private' or 'public'

  const UpdateFamilyRequest({
    required this.familyId,
    required this.ownerId,
    required this.name,
    this.logo,
    required this.description,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'owner_id': ownerId,
      'name': name,
      'logo': logo ?? '',
      'description': description,
      'type': type,
    };
    // ignore: avoid_print
    print('[UpdateFamilyRequest] Sending to API: $map (familyId: $familyId)');
    return map;
  }
}

