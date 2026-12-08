import 'package:flutter/cupertino.dart';

import '../../constant/themes/ludo_board_theme.dart';

class AssetThemeService extends ChangeNotifier {
  AssetTheme _currentTheme = AssetThemes.colorful;

  AssetTheme get theme => _currentTheme;

  // List<AssetTheme> get availableThemes => AssetThemes.all();

  void setTheme(AssetTheme theme) {
    if (_currentTheme == theme) return;
    _currentTheme = theme;
    notifyListeners();
  }

  // void setThemeByName(String name) {
  //   final theme = availableThemes.firstWhere(
  //         (t) => t.name == name,
  //     orElse: () => AssetThemes.classic,
  //   );
  //   setTheme(theme);
  // }

  // void nextTheme() {
  //   final index = availableThemes.indexOf(_currentTheme);
  //   final next = (index + 1) % availableThemes.length;
  //   _currentTheme = availableThemes[next];
  //   notifyListeners();
  // }
}
