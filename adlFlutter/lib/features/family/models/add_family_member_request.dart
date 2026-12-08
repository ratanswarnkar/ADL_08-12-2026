/// Request model for Add Family Member API
class AddFamilyMemberRequest {
  final int familyId;
  final int userId;

  const AddFamilyMemberRequest({
    required this.familyId,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
        'family_id': familyId,
        'user_id': userId,
      };
}
