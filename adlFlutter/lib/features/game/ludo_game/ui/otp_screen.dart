// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ludo_game/generated/assets.dart';
// import 'package:ludo_game/ludo_game/res/const_text.dart';
// import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
// import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
// import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
// import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';
// import 'package:ludo_game/main.dart';
// import 'package:provider/provider.dart';
// import '../shared_common_widget/animation/animation_ludo_home_screen_common.dart';
// import '../shared_common_widget/common/game_action_btn.dart';
//
// class OtpVerifyScreen extends StatefulWidget {
//   final String phone;
//   const OtpVerifyScreen({super.key, required this.phone});
//
//   @override
//   State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
// }
//
// class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
//   // ── PIN style — single controller + display list ──
//   final TextEditingController _pinController = TextEditingController();
//   final FocusNode _pinFocus = FocusNode();
//   static const int _pinLength = 4;
//
//   String get _otp => _pinController.text;
//
//   @override
//   void dispose() {
//     _pinController.dispose();
//     _pinFocus.dispose();
//     super.dispose();
//   }
//
//   // ── Verify ──
//   Future<void> _verify(AuthProvider auth, UserProvider user) async {
//     if (_otp.length < _pinLength) return;
//      final profileP=context.read<ProfileProvider>();
//
//      final ok = await auth.verifyOtp(_otp, user,profileP);
//
//     if (!mounted) return;
//     if (ok) {
//       Navigator.pushAndRemoveUntil(context, CupertinoPageRoute(builder: (_) => const LudoHomeScreen()),
//             (_) => false,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer2<AuthProvider, UserProvider>(
//       builder: (ctx, auth, user, _) {
//         return Scaffold(
//           body: Stack(
//             children: [
//               // Background
//               Container(
//                 decoration: BoxDecoration(
//                   image: DecorationImage(
//                     image: Assets.assets.uiImage.ludobg.provider(),
//                     fit: BoxFit.fill,
//                   ),
//                 ),
//               ),
//
//               SafeArea(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 30),
//
//                       // Back button
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             padding: const EdgeInsets.all(10),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.08),
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                   color: Colors.white.withOpacity(0.15)),
//                             ),
//                             child: const Icon(Icons.arrow_back_ios_new,
//                                 color: Colors.white, size: 18),
//                           ),
//                         ),
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       // Logo
//                       Assets.assets.uiImage.ludoLogo.image(
//                         width: screenWidth * 0.35,
//                         height: screenHeight * 0.13,
//                         fit: BoxFit.contain,
//                       ),
//                       const AnimatedShimmerText(
//                         text: "LUDO KING",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 26,
//                           fontWeight: FontWeight.w900,
//                           letterSpacing: 5,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _dot(4, const Color(0xFFFFD700).withAlpha(80)),
//                           const SizedBox(width: 4),
//                           _dot(6, const Color(0xFFFFD700)),
//                           const SizedBox(width: 4),
//                           AnimatedRotationWidget(
//                             child: const Text('🎲',
//                                 style: TextStyle(fontSize: 26)),
//                           ),
//                           const SizedBox(width: 4),
//                           _dot(6, const Color(0xFFFFD700)),
//                           const SizedBox(width: 4),
//                           _dot(4, const Color(0xFFFFD700).withAlpha(80)),
//                         ],
//                       ),
//
//                       const SizedBox(height: 36),
//
//                       // Glass Card
//                       Container(
//                         padding: const EdgeInsets.all(24),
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
//                             ConstText(
//                               text: 'OTP Verification',
//                               color: Colors.white,
//                               fontSize: 20,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: 0.5,
//                             ),
//                             const SizedBox(height: 6),
//                             ConstText(
//                               text:
//                               'Enter the 4-digit code sent to\n+91 ${widget.phone}',
//                               color: Colors.white60,
//                               fontSize: 12,
//                               textAlign: TextAlign.center,
//                             ),
//
//                             const SizedBox(height: 28),
//
//                             // ── PIN style OTP boxes ──
//                             GestureDetector(
//                               onTap: () => _pinFocus.requestFocus(),
//                               child: Stack(
//                                 children: [
//                                   // Hidden real input
//                                   SizedBox(
//                                     width: 0,
//                                     height: 0,
//                                     child: TextField(
//                                       controller: _pinController,
//                                       focusNode: _pinFocus,
//                                       maxLength: _pinLength,
//                                       keyboardType: TextInputType.number,
//                                       inputFormatters: [
//                                         FilteringTextInputFormatter.digitsOnly
//                                       ],
//                                       decoration: const InputDecoration(
//                                         counterText: '',
//                                         border: InputBorder.none,
//                                       ),
//                                       onChanged: (_) => setState(() {}),
//                                     ),
//                                   ),
//
//                                   // Visual PIN boxes
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceEvenly,
//                                     children: List.generate(_pinLength, (i) {
//                                       final filled =
//                                           i < _pinController.text.length;
//                                       final isActive =
//                                           i == _pinController.text.length &&
//                                               _pinFocus.hasFocus;
//
//                                       return AnimatedContainer(
//                                         duration:
//                                         const Duration(milliseconds: 200),
//                                         width: 58,
//                                         height: 62,
//                                         decoration: BoxDecoration(
//                                           borderRadius:
//                                           BorderRadius.circular(14),
//                                           gradient: LinearGradient(
//                                             colors: filled
//                                                 ? [
//                                               const Color(0xFFFFD700)
//                                                   .withOpacity(0.25),
//                                               const Color(0xFFFFD700)
//                                                   .withOpacity(0.1),
//                                             ]
//                                                 : [
//                                               Colors.black
//                                                   .withOpacity(0.5),
//                                               Colors.black
//                                                   .withOpacity(0.3),
//                                             ],
//                                           ),
//                                           border: Border.all(
//                                             color: filled
//                                                 ? const Color(0xFFFFD700)
//                                                 .withOpacity(0.8)
//                                                 : isActive
//                                                 ? Colors.white
//                                                 .withOpacity(0.6)
//                                                 : Colors.white
//                                                 .withOpacity(0.2),
//                                             width: filled || isActive ? 2 : 1,
//                                           ),
//                                           boxShadow: filled
//                                               ? [
//                                             BoxShadow(
//                                               color: const Color(
//                                                   0xFFFFD700)
//                                                   .withOpacity(0.35),
//                                               blurRadius: 12,
//                                               spreadRadius: 1,
//                                             )
//                                           ]
//                                               : [],
//                                         ),
//                                         child: Center(
//                                           child: filled
//                                               ? Container(
//                                             // ● dot for filled
//                                             width: 14,
//                                             height: 14,
//                                             decoration:
//                                             const BoxDecoration(
//                                               shape: BoxShape.circle,
//                                               color: Color(0xFFFFD700),
//                                             ),
//                                           )
//                                               : isActive
//                                               ? Container(
//                                             // cursor blink
//                                             width: 2,
//                                             height: 24,
//                                             color: Colors.white70,
//                                           )
//                                               : const SizedBox(),
//                                         ),
//                                       );
//                                     }),
//                                   ),
//                                 ],
//                               ),
//                             ),
//
//                             // Error
//                             if (auth.state == AuthState.error) ...[
//                               const SizedBox(height: 12),
//                               ConstText(
//                                 text: auth.errorMsg,
//                                 color: Colors.redAccent,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ],
//
//                             const SizedBox(height: 28),
//
//                             // Verify Button
//                             auth.isLoading
//                                 ? const Center(
//                                 child: CircularProgressIndicator(
//                                     color: Color(0xFFFFD700)))
//                                 : GameActionButton(
//                               text: 'Verify OTP',
//                               onTap: () => _verify(auth, user), // ✅
//                             ),
//
//                             const SizedBox(height: 18),
//
//                             // Resend
//                             Center(
//                               child: auth.resendSeconds > 0
//                                   ? ConstText(
//                                 text:
//                                 'Resend OTP in ${auth.resendSeconds}s',
//                                 color: Colors.white38,
//                                 fontSize: 12,
//                               )
//                                   : GestureDetector(
//                                 onTap: () =>
//                                     auth.sendOtp(widget.phone),
//                                 child: const ConstText(
//                                   text: 'Resend OTP',
//                                   color: Color(0xFFFFD700),
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 10),
//                           ],
//                         ),
//                       ),
//
//                       const SizedBox(height: 30),
//
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _dot(4, Colors.yellow.withOpacity(0.5)),
//                           const SizedBox(width: 4),
//                           _dot(6, Colors.yellow),
//                           const SizedBox(width: 6),
//                           AnimatedRotationWidget(
//                               child: const Text('🎲',
//                                   style: TextStyle(fontSize: 20))),
//                           const SizedBox(width: 6),
//                           _dot(6, Colors.yellow),
//                           const SizedBox(width: 4),
//                           _dot(4, Colors.yellow.withOpacity(0.5)),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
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
