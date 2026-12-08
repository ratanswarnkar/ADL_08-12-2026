// import 'package:flutter/material.dart';
// import 'package:grandMastii/features/game/ludo_game/offline/ui/widget/game_offline_winner_popup.dart';
// import 'package:grandMastii/features/game/ludo_game/offline/ui/widget/game_setting_sheet.dart';
// import 'package:provider/provider.dart';
// import '../../../../../generated/assets.dart';
// import '../../constant/audio/audio_service.dart';
// import '../../constant/enum/enum.dart';
// import '../../shared_common_widget/common/exit_app_bottom_sheet.dart';
// import '../../shared_common_widget/game_setting_toggle_btn_widget.dart';
// import '../provider/offline_game_provider.dart';
// import 'ludo_board_design/offline_ludo_board.dart';
//
// class LudoOfflineScreen extends StatefulWidget {
//   const LudoOfflineScreen({super.key});
//
//   @override
//   State<LudoOfflineScreen> createState() => _LudoOfflineScreenState();
// }
//
// class _LudoOfflineScreenState extends State<LudoOfflineScreen>
//     with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     if (AudioService.instance.bgMusicEnabled) {
//       AudioService.instance.playBgMusic();
//     }
//   }
//
//   void _showOptionsMenu(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (_) => GameOfflineSettingSheet(),
//     );
//   }
//
//   void _showExitSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (_) => const ExitGameBottomSheet(),
//     );
//   }
//
//   @override
//   void dispose() {
//     AudioService.instance.pauseBgMusic();
//
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final audio = AudioService.instance;
//
//     if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.inactive ||
//         state == AppLifecycleState.detached) {
//       /// app background / minimize
//       audio.pauseBgMusic();
//     }
//     if (state == AppLifecycleState.resumed) {
//       /// app open again
//       if (audio.bgMusicEnabled) {
//         audio.playBgMusic();
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) {
//         if (didPop) return;
//
//         /// exit popup
//         _showExitSheet();
//       },
//       child: SafeArea(
//         top: false,
//         child: Scaffold(
//           body: Container(
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 image: Assets.assets.ludo.uiImage.ludobg.provider(),
//                 fit: BoxFit.fill,
//               ),
//             ),
//             child: Stack(
//               alignment: AlignmentGeometry.center,
//               // mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Center(child: LudoBoard()),
//                 Positioned(
//                   top: MediaQuery.of(context).padding.top + 12,
//                   right: 16,
//                   child: GameSettingMenuBtn(
//                     onTap: () => _showOptionsMenu(context),
//                   ),
//                 ),
//                 if (game.phase == GamePhase.gameOver) GameOfflineWinnerPopUp(),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
