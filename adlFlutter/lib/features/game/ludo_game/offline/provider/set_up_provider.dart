// import 'package:flutter/foundation.dart';
//
// import '../../constant/enum/enum.dart';
// import '../../constant/game_helper/game_helper.dart';
//
// class SetupProvider extends ChangeNotifier {
//   // ---------------- PLAYER COUNT ----------------
//   int playerCount = 2;
//
//   // ---------------- 2 PLAYER ----------------
//   PlayerColor? selectedPairPrimary;
//
//   // ---------------- 3 PLAYER ----------------
//   List<PlayerColor> threePlayerColors = List.from(
//     GameHelper.defaultThreePlayers,
//   );
//
//   // ---------------- SET PLAYER COUNT ----------------
//   void selectPlayerCount(int count) {
//     playerCount = count;
//     selectedPairPrimary = null;
//     threePlayerColors = List.from(GameHelper.defaultThreePlayers);
//     notifyListeners();
//   }
//
//   // ---------------- 2 PLAYER PAIR ----------------
//   void selectTwoPlayerPair(PlayerColor primary) {
//     selectedPairPrimary = primary;
//     notifyListeners();
//   }
//
//   List<PlayerColor> _twoPlayerColors() {
//     if (selectedPairPrimary == null) {
//       throw Exception('2 player requires pair selection');
//     }
//     return [
//       selectedPairPrimary!,
//       GameHelper.oppositeColor[selectedPairPrimary!]!,
//     ];
//   }
//
//   // ---------------- 3 PLAYER ----------------
//   void selectThreePlayerColor(int index, PlayerColor color) {
//     if (threePlayerColors.contains(color)) {
//       final otherIndex = threePlayerColors.indexOf(color);
//       threePlayerColors[otherIndex] = threePlayerColors[index];
//     }
//     threePlayerColors[index] = color;
//     notifyListeners();
//   }
//
//   // ---------------- FINAL COLORS (🔥 MAIN METHOD) ----------------
//   List<PlayerColor> get finalColors {
//     if (playerCount == 2) {
//       return _twoPlayerColors();
//     }
//
//     if (playerCount == 3) {
//       return threePlayerColors;
//     }
//
//     // 4 player
//     return PlayerColor.values.toList();
//   }
//
//   // ---------------- UI HELPERS ----------------
//   bool isColorActive(PlayerColor color) {
//     return finalColors.contains(color);
//   }
// }
