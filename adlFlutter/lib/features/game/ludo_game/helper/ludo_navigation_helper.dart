import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';

/// Clears Ludo screens pushed via [Navigator] and returns to the main app home.
///
/// Deferred to the next frame so navigation never runs while the navigator is
/// still handling a dialog pop or back gesture.
void exitLudoToAppHome(BuildContext context) {
  final router = GoRouter.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);

  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
    router.go(RoutePath.home);
  });
}
