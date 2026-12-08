// import 'package:flutter/material.dart';
// import 'package:ludo_game/ludo_game/res/const_text.dart';
// import 'package:ludo_game/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
// import 'package:ludo_game/ludo_game/shared_common_widget/common/game_action_btn.dart';
// import 'package:ludo_game/ludo_game/ui/otp_screen.dart';
// import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
// import 'package:ludo_game/main.dart';
//
// import 'package:provider/provider.dart';
//
//
// class PremiumLudoLogin extends StatelessWidget {
//   PremiumLudoLogin({super.key});
//
//   final TextEditingController phoneCtrl = TextEditingController();
//
//   Future<void> _sendOtp(BuildContext context) async {
//     final vm = context.read<AuthProvider>();
//     await vm.sendOtp(phoneCtrl.text.trim());
//
//     if (!context.mounted) return;
//     if (vm.state == AuthState.otpSent) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ChangeNotifierProvider.value(
//             value: vm,
//             child: OtpVerifyScreen(phone: phoneCtrl.text.trim()),
//           ),
//         ),
//       );
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AuthProvider>(
//       builder: (ctx, auth, _) {
//         final isLoading = auth.state == AuthState.loading;
//
//         return Scaffold(
//           resizeToAvoidBottomInset: true,
//           body: Stack(
//             children: [
//               // ── Background ─────────────────────────────────
//               Container(
//                 decoration: const BoxDecoration(
//                   image: DecorationImage(
//                     image: AssetImage('assets/uiImage/ludobg.png'),
//                     fit: BoxFit.fill,
//                   ),
//                 ),
//               ),
//
//               SafeArea(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 70),
//
//                       Column(
//                         children: [
//                           Image.asset(
//                             'assets/uiImage/ludo_logo.png',
//                             width: screenWidth * 0.4,
//                             height: screenHeight * 0.16,
//                             fit: BoxFit.fill,
//                           ),
//                           const AnimatedShimmerText(
//                             text: "LUDO KING",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 28,
//                               fontWeight: FontWeight.w900,
//                               letterSpacing: 5,
//                             ),
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               _dot(4, const Color(0xFFFFD700).withAlpha(80)),
//                               const SizedBox(width: 4),
//                               _dot(6, const Color(0xFFFFD700)),
//                               const SizedBox(width: 4),
//                               AnimatedRotationWidget(
//                                 child: const ConstText(text: '🎲', fontSize: 30),
//                               ),
//                               const SizedBox(width: 4),
//                               _dot(6, const Color(0xFFFFD700)),
//                               const SizedBox(width: 4),
//                               _dot(4, const Color(0xFFFFD700).withAlpha(80)),
//                             ],
//                           ),
//                           ConstText(
//                             text: "Sign in to continue",
//                             color: Colors.white70,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ],
//                       ),
//
//                        SizedBox(height: 40),
//
//                       Container(
//                         margin: const EdgeInsets.symmetric(horizontal: 20),
//                         padding: const EdgeInsets.all(22),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(22),
//                           gradient: LinearGradient(
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                             colors: [
//                               Colors.white.withOpacity(0.08),
//                               Colors.white.withOpacity(0.02),
//                             ],
//                           ),
//                           border: Border.all(
//                               color: Colors.white.withOpacity(0.2), width: 1.2),
//                           boxShadow: [
//                             BoxShadow(
//                                 color: Colors.black.withOpacity(0.6),
//                                 blurRadius: 25,
//                                 offset: const Offset(0, 10)),
//                             BoxShadow(
//                                 color: Colors.blue.withOpacity(0.15),
//                                 blurRadius: 30,
//                                 spreadRadius: 2),
//                           ],
//                         ),
//                         child: Column(
//                           children: [
//                             // Label
//                             Align(
//                               alignment: Alignment.centerLeft,
//                               child: ConstText(
//                                 text: "MOBILE NUMBER",
//                                 color: Colors.white70,
//                                 fontSize: 11,
//                                 letterSpacing: 1.2,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             const SizedBox(height: 10),
//
//                             // Input
//                             Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(14),
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Colors.black.withOpacity(0.5),
//                                     Colors.black.withOpacity(0.3),
//                                   ],
//                                 ),
//                                 border: Border.all(
//                                     color: Colors.white.withOpacity(0.25)),
//                                 boxShadow: [
//                                   BoxShadow(
//                                       color: Colors.white.withOpacity(0.05),
//                                       blurRadius: 10,
//                                       spreadRadius: 1)
//                                 ],
//                               ),
//                               child: Row(
//                                 children: [
//                                   const Padding(
//                                     padding:
//                                     EdgeInsets.symmetric(horizontal: 12),
//                                     child: ConstText(
//                                       text: "+91",
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                   Container(
//                                       width: 1, height: 22, color: Colors.white12),
//                                   Expanded(
//                                     child: TextField(
//                                       controller: phoneCtrl,
//                                       style: const TextStyle(
//                                           color: Colors.white,
//                                           fontWeight: FontWeight.w500),
//                                       keyboardType: TextInputType.phone,
//                                       maxLength: 10,
//                                       decoration: InputDecoration(
//                                         counterText: '',
//                                         hintText: "Enter 10-digit number",
//                                         hintStyle: TextStyle(
//                                             color: Colors.white.withOpacity(0.4),
//                                             fontFamily: "Poppins"),
//                                         border: InputBorder.none,
//                                         contentPadding:
//                                         const EdgeInsets.symmetric(
//                                             horizontal: 12),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//
//                             // Error
//                             // if (auth.state == AuthState.error) ...[
//                             //   const SizedBox(height: 8),
//                             //   Align(
//                             //     alignment: Alignment.centerLeft,
//                             //     child: ConstText(
//                             //       text: auth.errorMsg,
//                             //       color: Colors.redAccent,
//                             //       fontSize: 11,
//                             //       fontWeight: FontWeight.w600,
//                             //     ),
//                             //   ),
//                             // ],
//
//                             const SizedBox(height: 24),
//
//                             isLoading
//                                 ? const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Color(0xFFFFD700)))
//                                 : GameActionButton(
//                               text: "Send OTP",
//                               onTap: () => _sendOtp(context),
//                             ),
//
//                             const SizedBox(height: 14),
//
//                             ConstText(
//                               text: "By continuing you agree to Terms",
//                               color: Colors.white.withOpacity(0.5),
//                               fontSize: 11,
//                             ),
//                           ],
//                         ),
//                       ),
//
//                        // Spacer(),
//
//                       // Row(
//                       //   mainAxisAlignment: MainAxisAlignment.center,
//                       //   children: [
//                       //     _dot(4, Colors.yellow.withOpacity(0.5)),
//                       //     const SizedBox(width: 4),
//                       //     _dot(6, Colors.yellow),
//                       //     const SizedBox(width: 6),
//                       //     AnimatedRotationWidget(
//                       //         child: const Text("🎲",
//                       //             style: TextStyle(fontSize: 20))),
//                       //     const SizedBox(width: 6),
//                       //     _dot(6, Colors.yellow),
//                       //     const SizedBox(width: 4),
//                       //     _dot(4, Colors.yellow.withOpacity(0.5)),
//                       //   ],
//                       // ),
//                       //  SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _dot(double size, Color color) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//   );
// }
