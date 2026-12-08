// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:ludo_game/generated/assets.dart';
// import 'package:ludo_game/ludo_game/online/service/agora_service.dart';
// import 'package:ludo_game/ludo_game/res/const_text.dart';
// import 'package:ludo_game/ludo_game/ui/login_screen.dart';
// import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
// import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
// import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';
// import 'package:provider/provider.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
//
//   late AnimationController _controller;
//   late Animation<double> _fadeAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
//         .animate(CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeIn,
//     ));
//
//     _controller.forward();
//
//     WidgetsBinding.instance.addPostFrameCallback((_){
//       _checkLogin();
//     });
//
//
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//
//   Future<void> _checkLogin() async {
//      await Future.delayed(const Duration(seconds: 3));
//      // await AgoraManager().initAgora();
//     if (!mounted) return;
//
//     try {
//       final userProvider = context.read<UserProvider>();
//       final authProvider = context.read<ProfileProvider>();
//
//
//       final isLoggedIn = await userProvider.loadUser();
//
//       if (!mounted) return;
//
//       if (isLoggedIn) {
//         await authProvider.fetchProfile();
//         Navigator.pushReplacement(
//           context,
//           CupertinoPageRoute(builder: (_) => const LudoHomeScreen()),
//         );
//       } else {
//         Navigator.pushReplacement(
//           context,
//           CupertinoPageRoute(builder: (_) => PremiumLudoLogin()),
//         );
//       }
//     } catch (e) {
//       if (!mounted) return;
//       Navigator.pushReplacement(
//         context,
//         CupertinoPageRoute(builder: (_) => PremiumLudoLogin()),
//       );
//     }
//   }  @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FadeTransition(
//         opacity: _fadeAnimation,
//         child: Container(
//           decoration:  BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color(0xFF1E1E2C),
//                 Color(0xFF2D2D44),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             image: DecorationImage(image:  Assets.assets.uiImage.ludobg.provider(),fit: BoxFit.fill)
//           ),
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//
//                 Image.asset(
//                   "assets/uiImage/ludo_logo.png",
//                   width: double.infinity,
//                 ),
//                 ConstText(text:
//                 "LUDO KING",
//                     fontSize: 28,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                     letterSpacing: 2,
//                 ),
//
//                  SizedBox(height: 10),
//
//                  ConstText(text:
//                   "Play • Compete • Win",
//                     fontSize: 14,
//                     color: Colors.white70,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
