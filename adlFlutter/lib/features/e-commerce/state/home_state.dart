class HomeState {
  final int selectedTab;

  HomeState({required this.selectedTab});

  HomeState copyWith({int? selectedTab}) {
    return HomeState(selectedTab: selectedTab ?? this.selectedTab);
  }
}
