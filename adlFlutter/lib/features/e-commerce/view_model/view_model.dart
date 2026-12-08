import 'package:state_notifier/state_notifier.dart';

import '../state/home_state.dart';

class HomeViewModel extends StateNotifier<HomeState> {
  HomeViewModel() : super(HomeState(selectedTab: 0));

  void changeTab(int index) {
    state = state.copyWith(selectedTab: index);
  }
}
