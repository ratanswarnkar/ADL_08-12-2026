/// Request model for Family Announcement Update API
/// Endpoint: family-update/{familyId}
/// Body: {"family_announcement": "..."}
class UpdateFamilyAnnouncementRequest {
  final int familyId;
  final String familyAnnouncement;

  const UpdateFamilyAnnouncementRequest({
    required this.familyId,
    required this.familyAnnouncement,
  });

  Map<String, dynamic> toJson() {
    return {'family_announcement': familyAnnouncement};
  }
}
