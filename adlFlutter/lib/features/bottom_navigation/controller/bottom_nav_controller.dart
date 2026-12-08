import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/auth/state/auth_state.dart';

import 'bottom_nav_state.dart';

class BottomNavController extends StateNotifier<BottomNavState> {
  BottomNavController() : super(const BottomNavState());

  void setIndex(int index) {
    if (index < 0 || index >= BottomNavItem.values.length) return;
    if (index == state.currentIndex) return;
    state = state.copyWith(currentIndex: index);
  }

  void reset() {
    if (state.currentIndex == 0) return;
    state = const BottomNavState();
  }
}

final bottomNavControllerProvider =
    StateNotifierProvider<BottomNavController, BottomNavState>(
  (ref) {
    final controller = BottomNavController();

    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      final prevAuthenticated = previous?.status == AuthStatus.authenticated;
      final nextAuthenticated = next.status == AuthStatus.authenticated;

      if (prevAuthenticated != nextAuthenticated) {
        controller.reset();
      }
    }, fireImmediately: true);

    return controller;
  },
);

