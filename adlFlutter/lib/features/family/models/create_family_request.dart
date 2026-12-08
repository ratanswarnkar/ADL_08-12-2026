/// Request model for Create Family API
/// API format: name, logo, description, owner_id, type, family_create_cost
/// type: 'private' | 'public'
class CreateFamilyRequest {
  final String name;
  final int ownerId;
  final String? logo;
  final String type; // 'private' or 'public'
  final int familyCreateCost;
  final String description; // family tag value

  const CreateFamilyRequest({
    required this.name,
    required this.ownerId,
    this.logo,
    required this.type,
    required this.familyCreateCost,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'logo': logo ?? '',
      'description': description,
      'owner_id': ownerId,
      'type': type,
      'family_create_cost': familyCreateCost,
    };
    // ignore: avoid_print
    print('[CreateFamilyRequest] Sending to API: $map');
    return map;
  }
}
