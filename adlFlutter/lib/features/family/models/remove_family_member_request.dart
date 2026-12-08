/// Request model for POST /api/family-remove-member
class RemoveFamilyMemberRequest {
  final int familyId;
  final int userId;
  final int actionBy;

  const RemoveFamilyMemberRequest({
    required this.familyId,
    required this.userId,
    required this.actionBy,
  });

  Map<String, dynamic> toJson() => {
        'family_id': familyId,
        'user_id': userId,
        'action_by': actionBy,
      };
}
