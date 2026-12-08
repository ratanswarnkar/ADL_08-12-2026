import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/route_name.dart';
import '../../../auth/models/user_data.dart';
import '../../../bottom_navigation/controller/bottom_nav_controller.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../models/agency.dart';
import '../providers/agency_details_provider.dart';

bool userHasAgency(UserData? user) {
  final id = user?.agencyId ?? user?.myAgency?.id;
  return id != null && id > 0;
}

int? resolveAgencyId(UserData? user, {Agency? agency, int? agencyId}) {
  final id = agencyId ?? user?.agencyId ?? user?.myAgency?.id ?? agency?.id;
  if (id == null || id <= 0) return null;
  return id;
}

String routeForAgency(Agency? agency) {
  if (agency == null) return RoutePath.allAgencies;
  if (agency.isApproved) return RoutePath.myAgencyScreen;
  if (agency.isPending) return RoutePath.agencySection;
  // Applied/created but status unknown — still show owned/applied agency UI.
  return RoutePath.agencySection;
}

/// Route when we may only have agency id (details still loading / stub).
String resolveAgencyRoute(UserData? user, Agency? agency) {
  final id = resolveAgencyId(user, agency: agency);
  if (id == null) return RoutePath.allAgencies;

  final resolvedAgency = agency ?? user?.myAgency;
  if (resolvedAgency == null || resolvedAgency.id <= 0) {
    return RoutePath.agencySection;
  }
  return routeForAgency(resolvedAgency);
}

/// Pop agency flows and land on Profile (Me) tab.
void navigateBackToProfile(BuildContext context, WidgetRef ref) {
  // Bottom nav IndexedStack: 0 home, 1 ecommerce, 2 room, 3 chat, 4 profile
  ref.read(bottomNavControllerProvider.notifier).setIndex(4);
  if (!context.mounted) return;
  context.go(RoutePath.home);
}

/// After create/join success: refresh profile + agency, then return to Profile.
Future<Agency?> refreshAgencyAndReturnToProfile(
  BuildContext context,
  WidgetRef ref, {
  int? agencyId,
}) async {
  ref.invalidate(localUserProvider);
  UserData? user;
  try {
    user = await ref.read(localUserProvider.future);
  } catch (_) {
    user = ref.read(localUserProvider).asData?.value;
  }

  final resolvedId = resolveAgencyId(user, agencyId: agencyId);

  Agency? agency;
  if (resolvedId != null) {
    agency = await ref
        .read(agencyDetailsProvider.notifier)
        .refresh(agencyId: resolvedId);
    ref.invalidate(localUserProvider);
    try {
      await ref.read(localUserProvider.future);
    } catch (_) {}
  }

  if (!context.mounted) return agency;
  navigateBackToProfile(context, ref);
  return agency;
}

/// Open the user's agency screen (pending section or live dashboard).
Future<Agency?> refreshAndOpenUserAgency(
  BuildContext context,
  WidgetRef ref, {
  int? agencyId,
  bool replace = true,
}) async {
  ref.invalidate(localUserProvider);
  UserData? user;
  try {
    user = await ref.read(localUserProvider.future);
  } catch (_) {
    user = ref.read(localUserProvider).asData?.value;
  }

  final resolvedId = resolveAgencyId(user, agencyId: agencyId);

  if (resolvedId == null) {
    if (!context.mounted) return null;
    if (replace) {
      context.pushReplacement(RoutePath.allAgencies);
    } else {
      context.push(RoutePath.allAgencies);
    }
    return null;
  }

  final agency = await ref
      .read(agencyDetailsProvider.notifier)
      .refresh(agencyId: resolvedId);

  if (!context.mounted) return agency;

  try {
    user = await ref.read(localUserProvider.future);
  } catch (_) {}

  final target = resolveAgencyRoute(user, agency);
  if (replace) {
    context.pushReplacement(target);
  } else {
    context.push(target);
  }
  return agency;
}
