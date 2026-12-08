import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../view_model/live_kit_video_viewmodel.dart';

final callTypeProvider = StateProvider<bool>((ref) => true);
final liveKitControllerProvider = ChangeNotifierProvider<LiveKitController>((
  ref,
) {
  return LiveKitController();
});

final messageControllerProvider = Provider<TextEditingController>((ref) {
  return TextEditingController();
});
