/// Request model for Quit Family API
class QuitFamilyRequest {
  final int familyId;
  final int userId;

  const QuitFamilyRequest({
    required this.familyId,
    required this.userId,
  });

  Map<String, dynamic> toJson() => {
        'family_id': familyId,
        'user_id': userId,
      };
}
