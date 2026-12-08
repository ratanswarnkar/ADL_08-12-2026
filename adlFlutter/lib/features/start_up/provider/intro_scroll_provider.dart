import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/intro_scroll_controller.dart';

final introScrollProvider = Provider.autoDispose<IntroScrollController>((ref) {
  final controller = IntroScrollController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

