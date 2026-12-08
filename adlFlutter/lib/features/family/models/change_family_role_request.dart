/// Request model for POST /api/family/change-role
class ChangeFamilyRoleRequest {
  final int familyId;
  final int userId;
  final String role; // e.g. "admin", "manager", "member"

  const ChangeFamilyRoleRequest({
    required this.familyId,
    required this.userId,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
        'family_id': familyId,
        'user_id': userId,
        'role': role,
      };
}
