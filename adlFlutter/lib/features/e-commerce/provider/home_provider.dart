import 'package:flutter_riverpod/legacy.dart';

import '../state/home_state.dart';
import '../view_model/view_model.dart';

final homeProvider = StateNotifierProvider<HomeViewModel, HomeState>((ref) {
  return HomeViewModel();
});
