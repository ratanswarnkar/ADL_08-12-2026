import '../models/agency.dart';
import '../models/agency_dashboard.dart';
import '../providers/agency_members_provider.dart';

/// True only when [userId] is the agency owner.
///
/// Do **not** treat `Agency.userId` as ownership — that field is often the
/// logged-in member from profile payloads and incorrectly hid Quit for joiners.
bool isAgencyOwner({
  required int? userId,
  AgencyDashboard? dashboard,
  AgencyMembersState? membersState,
  Agency? myAgency,
}) {
  if (userId == null || userId <= 0) return false;

  if (dashboard != null && dashboard.isOwnedBy(userId)) {
    return true;
  }

  if (membersState != null && membersState.isCurrentUserOwner(userId)) {
    return true;
  }

  if (myAgency != null &&
      myAgency.ownerUserId > 0 &&
      myAgency.ownerUserId == userId) {
    return true;
  }

  return false;
}

/// Invite is owner-only (not admins / hosts).
bool canInviteToAgency({
  required int? userId,
  AgencyDashboard? dashboard,
  AgencyMembersState? membersState,
  Agency? myAgency,
}) {
  return isAgencyOwner(
    userId: userId,
    dashboard: dashboard,
    membersState: membersState,
    myAgency: myAgency,
  );
}
