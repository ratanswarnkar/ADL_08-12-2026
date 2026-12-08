// import 'package:flutter/material.dart';
// import 'package:ludo_game/ludo_game/res/const_text.dart';
// import 'package:ludo_game/ludo_game/ui/login_screen.dart';
// import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
// import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
// import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';
// import 'package:provider/provider.dart';
// import 'package:cached_network_image/cached_network_image.dart';
//
//
// // class ProfileSheet extends StatefulWidget {
// //   const ProfileSheet({super.key});
// //
// //   @override
// //   State<ProfileSheet> createState() => _ProfileSheetState();
// // }
// //
// // class _ProfileSheetState extends State<ProfileSheet> {
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Consumer<ProfileProvider>(
// //       builder: (ctx, profile, _) {
// //
// //         if (profile.profileLoading) {
// //           return const SizedBox(
// //             height: 300,
// //             child: Center(
// //               child: CircularProgressIndicator(color: Color(0xFFFFD700)),
// //             ),
// //           );
// //         }
// //
// //         return Container(
// //           decoration: BoxDecoration(
// //             color: const Color(0xFF1A1A2E),
// //             borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
// //             border: Border.all(color: Colors.white.withOpacity(0.1)),
// //           ),
// //           child: SafeArea(
// //             child: Padding(
// //               padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //
// //                   _handle(),
// //                   const SizedBox(height: 20),
// //
// //                   // ── Avatar + Name + Phone ──
// //                   Row(
// //                     children: [
// //                       Container(
// //                         width: 64,
// //                         height: 64,
// //                         decoration: BoxDecoration(
// //                           shape: BoxShape.circle,
// //                           color: const Color(0xFFFFD700).withOpacity(0.15),
// //                           border: Border.all(
// //                             color: const Color(0xFFFFD700).withOpacity(0.5),
// //                             width: 2,
// //                           ),
// //                         ),
// //                         child: ClipOval(
// //                           child: profile.currentAvatarUrl.isNotEmpty
// //                               ? CachedNetworkImage(
// //                             imageUrl: profile.currentAvatarUrl,
// //                             fit: BoxFit.cover,
// //                             placeholder: (_, __) => const Center(
// //                               child: CircularProgressIndicator(
// //                                 strokeWidth: 2,
// //                                 color: Color(0xFFFFD700),
// //                               ),
// //                             ),
// //                             errorWidget: (_, __, ___) => const Icon(
// //                               Icons.person,
// //                               color: Colors.white54,
// //                               size: 32,
// //                             ),
// //                           )
// //                               : const Icon(
// //                             Icons.person,
// //                             color: Colors.white54,
// //                             size: 32,
// //                           ),
// //                         ),
// //                       ),
// //
// //                       const SizedBox(width: 16),
// //                       Expanded(
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             ConstText(
// //                               text: profile.userName,
// //                               color: Colors.white,
// //                               fontSize: 18,
// //                               fontWeight: FontWeight.w800,
// //                             ),
// //                             const SizedBox(height: 4),
// //                             ConstText(
// //                               text: profile.userPhone,
// //                               color: Colors.white.withAlpha(140),
// //                               fontSize: 13,
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                       GestureDetector(
// //                         onTap: () => _showEditNameDialog(context, profile),
// //                         child: Container(
// //                           padding: const EdgeInsets.all(8),
// //                           decoration: BoxDecoration(
// //                             color: Colors.white.withOpacity(0.08),
// //                             borderRadius: BorderRadius.circular(10),
// //                             border: Border.all(
// //                                 color: Colors.white.withOpacity(0.15)),
// //                           ),
// //                           child: const Icon(Icons.edit_outlined,
// //                               color: Colors.white, size: 18),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //
// //                   const SizedBox(height: 20),
// //
// //                   // ── Stats ──
// //                   Container(
// //                     padding: const EdgeInsets.symmetric(
// //                         vertical: 14, horizontal: 8),
// //                     decoration: BoxDecoration(
// //                       color: Colors.white.withOpacity(0.05),
// //                       borderRadius: BorderRadius.circular(14),
// //                       border:
// //                       Border.all(color: Colors.white.withOpacity(0.08)),
// //                     ),
// //                     child: Row(
// //                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //                       children: [
// //                         _statCell('🎮', '${profile.gamesPlayed}', 'Played'),
// //                         _dividerV(),
// //                         _statCell('🏆', '${profile.gamesWon}', 'Won'),
// //                         _dividerV(),
// //                         _statCell('💔', '${profile.gamesLost}', 'Lost'),
// //                         _dividerV(),
// //                         _statCell('📊', profile.winRate, 'Win rate'),
// //                       ],
// //                     ),
// //                   ),
// //
// //                   const SizedBox(height: 16),
// //
// //                   // ── Avatar picker — API list ──
// //                   Align(
// //                     alignment: Alignment.centerLeft,
// //                     child: ConstText(
// //                       text: 'Choose avatar',
// //                       color: Colors.white.withAlpha(160),
// //                       fontSize: 12,
// //                       fontWeight: FontWeight.w600,
// //                       letterSpacing: 0.5,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 10),
// //
// //                   SizedBox(
// //                     height: 70,
// //                     child: profile.apiAvatars.isEmpty
// //                         ? const SizedBox()
// //                         : ListView.separated(
// //                       scrollDirection: Axis.horizontal,
// //                       itemCount: profile.apiAvatars.length,
// //                       separatorBuilder: (_, __) =>
// //                       const SizedBox(width: 10),
// //                       itemBuilder: (_, i) {
// //                         final av = profile.apiAvatars[i];
// //                         final isSelected = profile.selectedAvatar?.id == av.id;
// //                         final imgUrl = profile.avatarUrl(av.avatar);
// //                         print(imgUrl);
// //
// //                         return GestureDetector(
// //                           onTap: () =>
// //                               profile.selectAvatarLocally(av),
// //                           child: Column(
// //                             children: [
// //                               AnimatedContainer(
// //                                 duration:
// //                                 const Duration(milliseconds: 200),
// //                                 width: 48,
// //                                 height: 48,
// //                                 decoration: BoxDecoration(
// //                                   shape: BoxShape.circle,
// //                                   border: Border.all(
// //                                     color: isSelected
// //                                         ? const Color(0xFFFFD700)
// //                                         : Colors.white.withOpacity(0.15),
// //                                     width: isSelected ? 2.5 : 1,
// //                                   ),
// //                                   boxShadow: isSelected
// //                                       ? [
// //                                     BoxShadow(
// //                                       color: const Color(0xFFFFD700)
// //                                           .withOpacity(0.4),
// //                                       blurRadius: 8,
// //                                       spreadRadius: 1,
// //                                     )
// //                                   ]
// //                                       : [],
// //                                 ),
// //                                 child: ClipOval(
// //                                   child: CachedNetworkImage(
// //                                     imageUrl: imgUrl,
// //                                     fit: BoxFit.cover,
// //                                     placeholder: (_, __) => Container(
// //                                       color: Colors.white
// //                                           .withOpacity(0.06),
// //                                     ),
// //                                     errorWidget: (_, __, ___) =>
// //                                         Container(
// //                                           color: Colors.white
// //                                               .withOpacity(0.06),
// //                                           child: const Icon(Icons.person,
// //                                               color: Colors.white38,
// //                                               size: 20),
// //                                         ),
// //                                   ),
// //                                 ),
// //                               ),
// //                               // ✅ Price badge
// //                               if ((av.price ?? 0) > 0)
// //                                 Padding(
// //                                   padding: const EdgeInsets.only(top: 3),
// //                                   child: ConstText(
// //                                     text: '${av.price}🪙',
// //                                     fontSize: 9,
// //                                     color: const Color(0xFFFFD700),
// //                                   ),
// //                                 ),
// //                             ],
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ),
// //
// //                   const SizedBox(height: 20),
// //
// //                   // ── Update button ──
// //                   GestureDetector(
// //                     onTap: profile.editLoading
// //                         ? null
// //                         : () async {
// //                       final ok = await profile.updateProfile();
// //                       if (!context.mounted) return;
// //                       ScaffoldMessenger.of(context).showSnackBar(
// //                         SnackBar(
// //                           content: ConstText(text:ok
// //                               ? '✅ Profile updated!'
// //                               : '❌ Update failed'),
// //                           backgroundColor: ok
// //                               ? Colors.green
// //                               : Colors.redAccent,
// //                         ),
// //                       );
// //                     },
// //                     child: Container(
// //                       width: double.infinity,
// //                       padding: const EdgeInsets.symmetric(vertical: 14),
// //                       decoration: BoxDecoration(
// //                         gradient: const LinearGradient(
// //                           colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
// //                         ),
// //                         borderRadius: BorderRadius.circular(14),
// //                       ),
// //                       child: Center(
// //                         child: profile.editLoading
// //                             ? const SizedBox(
// //                           width: 20,
// //                           height: 20,
// //                           child: CircularProgressIndicator(
// //                             color: Colors.black,
// //                             strokeWidth: 2,
// //                           ),
// //                         )
// //                             : const ConstText(
// //                           text: 'Update Profile',
// //                           color: Colors.black,
// //                           fontSize: 14,
// //                           fontWeight: FontWeight.w800,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //
// //                   const SizedBox(height: 10),
// //
// //                   // ── Logout ──
// //                   GestureDetector(
// //                     onTap: () => _confirmLogout(context),
// //                     child: Container(
// //                       width: double.infinity,
// //                       padding: const EdgeInsets.symmetric(vertical: 14),
// //                       decoration: BoxDecoration(
// //                         color: Colors.red.withOpacity(0.12),
// //                         borderRadius: BorderRadius.circular(14),
// //                         border:
// //                         Border.all(color: Colors.red.withOpacity(0.3)),
// //                       ),
// //                       child: const Row(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children: [
// //                           Icon(Icons.logout_rounded,
// //                               color: Colors.redAccent, size: 18),
// //                           SizedBox(width: 8),
// //                           ConstText(
// //                             text: 'Logout',
// //                             color: Colors.redAccent,
// //                             fontSize: 14,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// //
// //   void _showEditNameDialog(BuildContext context, ProfileProvider profile) {
// //     final ctrl = TextEditingController(text: profile.userName);
// //     showDialog(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         backgroundColor: const Color(0xFF1A1A2E),
// //         shape: RoundedRectangleBorder(
// //           borderRadius: BorderRadius.circular(20),
// //           side: BorderSide(color: Colors.white.withOpacity(0.15)),
// //         ),
// //         title: const ConstText(
// //           text: '✏️ Edit Name',
// //           color: Colors.white,
// //           fontWeight: FontWeight.w800,
// //           fontSize: 16,
// //         ),
// //         content: TextField(
// //           controller: ctrl,
// //           style: const TextStyle(color: Colors.white),
// //           decoration: InputDecoration(
// //             hintText: 'Enter your name',
// //             hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
// //             filled: true,
// //             fillColor: Colors.white.withOpacity(0.06),
// //             border: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(12),
// //               borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
// //             ),
// //             enabledBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(12),
// //               borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
// //             ),
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(context),
// //             child: const ConstText(text: 'Cancel', color: Colors.white54),
// //           ),
// //           TextButton(
// //             onPressed: () async {
// //               Navigator.pop(context);
// //               // ✅ username bhi pass karo update mein
// //               await profile.updateProfile(username: ctrl.text);
// //             },
// //             child: const ConstText(
// //               text: 'Save',
// //               color: Color(0xFFFFD700),
// //               fontWeight: FontWeight.w800,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   void _confirmLogout(BuildContext context) {
// //     showDialog(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         backgroundColor: const Color(0xFF1A1A2E),
// //         shape: RoundedRectangleBorder(
// //           borderRadius: BorderRadius.circular(20),
// //           side: BorderSide(color: Colors.red.withOpacity(0.3)),
// //         ),
// //         title: const ConstText(
// //           text: '👋 Logout?',
// //           color: Colors.white,
// //           fontWeight: FontWeight.w800,
// //           fontSize: 16,
// //         ),
// //         content: const ConstText(
// //           text: 'Are you sure you want to logout?',
// //           color: Colors.white60,
// //           fontSize: 13,
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(context),
// //             child: const Text('Cancel',
// //                 style: TextStyle(color: Colors.white54)),
// //           ),
// //           TextButton(
// //             onPressed: () async {
// //               await context.read<UserProvider>().logout();
// //               context.read<AuthProvider>().reset();
// //               context.read<ProfileProvider>().clear();
// //               if (!context.mounted) return;
// //               Navigator.pushAndRemoveUntil(
// //                 context,
// //                 MaterialPageRoute(builder: (_) => PremiumLudoLogin()),
// //                     (_) => false,
// //               );
// //             },
// //             child: const ConstText(
// //               text: 'Logout',
// //               color: Colors.redAccent,
// //               fontWeight: FontWeight.w800,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _handle() => Container(
// //     width: 40,
// //     height: 4,
// //     decoration: BoxDecoration(
// //       color: Colors.white.withOpacity(0.2),
// //       borderRadius: BorderRadius.circular(2),
// //     ),
// //   );
// //
// //   Widget _statCell(String icon, String value, String label) => Column(
// //     mainAxisSize: MainAxisSize.min,
// //     children: [
// //       ConstText(text: icon, fontSize: 18),
// //       const SizedBox(height: 4),
// //       ConstText(
// //         text: value,
// //         color: const Color(0xFFFFD700),
// //         fontSize: 15,
// //         fontWeight: FontWeight.w800,
// //       ),
// //       ConstText(
// //           text: label,
// //           color: Colors.white.withAlpha(100),
// //           fontSize: 10),
// //     ],
// //   );
// //
// //   Widget _dividerV() =>
// //       Container(width: 1, height: 40, color: Colors.white.withOpacity(0.1));
// // }
//
// import 'package:flutter/services.dart';
//
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animCtrl;
//   late Animation<double> _fadeAnim;
//
//   @override
//   void initState() {
//     super.initState();
//     _animCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 600));
//     _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
//     _animCtrl.forward();
//   }
//
//   @override
//   void dispose() {
//     _animCtrl.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0D0D1A),
//       body: Consumer<ProfileProvider>(
//         builder: (ctx, profile, _) {
//           if (profile.profileLoading) {
//             return const Center(
//               child: CircularProgressIndicator(color: Color(0xFFFFD700)),
//             );
//           }
//           return FadeTransition(
//             opacity: _fadeAnim,
//             child: CustomScrollView(
//               slivers: [
//                 // ── AppBar ──
//                 SliverAppBar(
//                   expandedHeight: 220,
//                   pinned: true,
//                   backgroundColor: const Color(0xFF0D0D1A),
//                   leading: GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: Container(
//                       margin: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Icon(Icons.arrow_back_ios_new_rounded,
//                           color: Colors.white, size: 18),
//                     ),
//                   ),
//                   actions: [
//                     GestureDetector(
//                       onTap: () => _showEditNameDialog(context, profile),
//                       child: Container(
//                         margin: const EdgeInsets.all(8),
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 14, vertical: 8),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFFFD700).withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                               color: const Color(0xFFFFD700).withOpacity(0.4)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: const [
//                             Icon(Icons.edit_rounded,
//                                 color: Color(0xFFFFD700), size: 14),
//                             SizedBox(width: 4),
//                             ConstText(
//                               text: 'Edit',
//                               color: Color(0xFFFFD700),
//                               fontSize: 12,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                   flexibleSpace: FlexibleSpaceBar(
//                     background: Stack(
//                       children: [
//                         // BG gradient
//                         Container(
//                           decoration: const BoxDecoration(
//                             gradient: LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [Color(0xFF1A1040), Color(0xFF0D0D1A)],
//                             ),
//                           ),
//                         ),
//                         // Gold glow behind avatar
//                         Positioned(
//                           top: 60,
//                           left: 0,
//                           right: 0,
//                           child: Center(
//                             child: Container(
//                               width: 120,
//                               height: 120,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: const Color(0xFFFFD700)
//                                         .withOpacity(0.25),
//                                     blurRadius: 40,
//                                     spreadRadius: 10,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                         // Avatar
//                         Positioned(
//                           top: 60,
//                           left: 0,
//                           right: 0,
//                           child: Center(
//                             child: _AvatarWidget(
//                               url: profile.currentAvatarUrl,
//                               size: 100,
//                             ),
//                           ),
//                         ),
//                         // Name + phone
//                         Positioned(
//                           bottom: 16,
//                           left: 0,
//                           right: 0,
//                           child: Column(
//                             children: [
//                               ConstText(
//                                 text: profile.userName,
//                                 color: Colors.white,
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w900,
//                               ),
//                               const SizedBox(height: 4),
//                               ConstText(
//                                 text: profile.userPhone,
//                                 color: Colors.white.withOpacity(0.5),
//                                 fontSize: 13,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 SliverToBoxAdapter(
//                   child: Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 20),
//
//                         // ── Stats Row ──
//                         _sectionLabel('STATISTICS'),
//                         const SizedBox(height: 12),
//                         _StatsGrid(profile: profile),
//
//                         const SizedBox(height: 28),
//
//                         // ── Avatar Picker ──
//                         _sectionLabel('CHOOSE AVATAR'),
//                         const SizedBox(height: 12),
//                         _AvatarPicker(profile: profile),
//
//                         const SizedBox(height: 28),
//
//                         // ── Update Button ──
//                         _GoldButton(
//                           label: 'Update Profile',
//                           isLoading: profile.editLoading,
//                           onTap: () async {
//                             final ok = await profile.updateProfile();
//                             if (!context.mounted) return;
//                             _showSnack(context,
//                                 ok ? '✅ Profile updated!' : '❌ Update failed',
//                                 ok ? Colors.green : Colors.redAccent);
//                           },
//                         ),
//
//                         const SizedBox(height: 14),
//
//                         // ── Logout Button ──
//                         _DangerButton(
//                           label: 'Logout',
//                           icon: Icons.logout_rounded,
//                           onTap: () => _confirmLogout(context),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _sectionLabel(String text) => ConstText(
//     text: text,
//     color: Colors.white.withOpacity(0.4),
//     fontSize: 11,
//     fontWeight: FontWeight.w900,
//     letterSpacing: 1.8,
//   );
//
//   void _showEditNameDialog(BuildContext context, ProfileProvider profile) {
//     final ctrl = TextEditingController(text: profile.userName);
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: const Color(0xFF1A1A2E),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//           side: BorderSide(color: Colors.white.withOpacity(0.15)),
//         ),
//         title: const ConstText(
//           text: '✏️ Edit Name',
//           color: Colors.white,
//           fontWeight: FontWeight.w800,
//           fontSize: 16,
//         ),
//         content: TextField(
//           controller: ctrl,
//           style: const TextStyle(color: Colors.white),
//           decoration: InputDecoration(
//             hintText: 'Enter your name',
//             hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
//             filled: true,
//             fillColor: Colors.white.withOpacity(0.06),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide:
//               BorderSide(color: Colors.white.withOpacity(0.2)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide:
//               BorderSide(color: Colors.white.withOpacity(0.15)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide:
//               const BorderSide(color: Color(0xFFFFD700), width: 1.5),
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child:
//             const ConstText(text: 'Cancel', color: Colors.white54),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await profile.updateProfile(username: ctrl.text.trim());
//             },
//             child: const ConstText(
//               text: 'Save',
//               color: Color(0xFFFFD700),
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _confirmLogout(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: const Color(0xFF1A1A2E),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//           side: BorderSide(color: Colors.red.withOpacity(0.3)),
//         ),
//         title:  ConstText(
//           text: '👋 Logout?',
//           color: Colors.white,
//           fontWeight: FontWeight.w800,
//           fontSize: 16,
//         ),
//         content:  ConstText(
//           text: 'Are you sure you want to logout?',
//           color: Colors.white60,
//           fontSize: 13,
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const ConstText(
//                 text: 'Cancel', color: Colors.white54),
//           ),
//           TextButton(
//             onPressed: () async {
//               await context.read<UserProvider>().logout();
//               context.read<AuthProvider>().reset();
//               context.read<ProfileProvider>().clear();
//               if (!context.mounted) return;
//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => PremiumLudoLogin()),
//                     (_) => false,
//               );
//             },
//             child: const ConstText(
//               text: 'Logout',
//               color: Colors.redAccent,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showSnack(BuildContext ctx, String msg, Color color) {
//     ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
//       content: ConstText(text: msg),
//       backgroundColor: color,
//       behavior: SnackBarBehavior.floating,
//       shape:
//       RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//     ));
//   }
// }
//
// // ── Avatar Widget ──
// class _AvatarWidget extends StatelessWidget {
//   final String url;
//   final double size;
//   const _AvatarWidget({required this.url, this.size = 80});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         border: Border.all(color: const Color(0xFFFFD700), width: 2.5),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFFFFD700).withOpacity(0.3),
//             blurRadius: 16,
//             spreadRadius: 2,
//           ),
//         ],
//       ),
//       child: ClipOval(
//         child: url.isNotEmpty
//             ? CachedNetworkImage(
//           imageUrl: url,
//           fit: BoxFit.cover,
//           placeholder: (_, __) => Container(
//               color: Colors.white.withOpacity(0.06),
//               child: const Center(
//                   child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Color(0xFFFFD700)))),
//           errorWidget: (_, __, ___) => _placeholder(size),
//         )
//             : _placeholder(size),
//       ),
//     );
//   }
//
//   Widget _placeholder(double sz) => Container(
//     color: Colors.white.withOpacity(0.06),
//     child: Icon(Icons.person_rounded,
//         color: Colors.white38, size: sz * 0.5),
//   );
// }
//
// // ── Stats Grid ──
// class _StatsGrid extends StatelessWidget {
//   final ProfileProvider profile;
//   const _StatsGrid({required this.profile});
//
//   @override
//   Widget build(BuildContext context) {
//     final stats = [
//       ('🎮', '${profile.gamesPlayed}', 'Played'),
//       ('🏆', '${profile.gamesWon}', 'Won'),
//       ('💔', '${profile.gamesLost}', 'Lost'),
//       ('📊', profile.winRate, 'Win Rate'),
//     ];
//     return GridView.count(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisCount: 2,
//       padding: EdgeInsets.zero,
//       crossAxisSpacing: 12,
//       mainAxisSpacing: 12,
//       childAspectRatio: 2.2,
//       children: stats
//           .map((s) => _StatCard(emoji: s.$1, value: s.$2, label: s.$3))
//           .toList(),
//     );
//   }
// }
//
// class _StatCard extends StatelessWidget {
//   final String emoji, value, label;
//   const _StatCard(
//       {required this.emoji, required this.value, required this.label});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Row(
//         children: [
//           Text(emoji, style: const TextStyle(fontSize: 22)),
//           const SizedBox(width: 10),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ConstText(
//                 text: value,
//                 color: const Color(0xFFFFD700),
//                 fontSize: 18,
//                 fontWeight: FontWeight.w900,
//               ),
//               ConstText(
//                 text: label,
//                 color: Colors.white.withOpacity(0.45),
//                 fontSize: 11,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Avatar Picker ──
// class _AvatarPicker extends StatelessWidget {
//   final ProfileProvider profile;
//   const _AvatarPicker({required this.profile});
//
//   @override
//   Widget build(BuildContext context) {
//     if (profile.apiAvatars.isEmpty) return const SizedBox();
//     return SizedBox(
//       height: 80,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         itemCount: profile.apiAvatars.length,
//         padding: EdgeInsets.zero,
//         separatorBuilder: (_, __) => const SizedBox(width: 10),
//         itemBuilder: (_, i) {
//           final av = profile.apiAvatars[i];
//           final isSelected = profile.selectedAvatar?.id == av.id;
//           final imgUrl = profile.avatarUrl(av.avatar);
//           return GestureDetector(
//             onTap: () {
//               HapticFeedback.selectionClick();
//               profile.selectAvatarLocally(av);
//             },
//             child: Column(
//               children: [
//                 AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   width: 54,
//                   height: 54,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                       color: isSelected
//                           ? const Color(0xFFFFD700)
//                           : Colors.white.withOpacity(0.15),
//                       width: isSelected ? 2.5 : 1,
//                     ),
//                     boxShadow: isSelected
//                         ? [
//                       BoxShadow(
//                         color:
//                         const Color(0xFFFFD700).withOpacity(0.5),
//                         blurRadius: 10,
//                         spreadRadius: 1,
//                       )
//                     ]
//                         : [],
//                   ),
//                   child: ClipOval(
//                     child: CachedNetworkImage(
//                       imageUrl: imgUrl,
//                       fit: BoxFit.cover,
//                       placeholder: (_, __) => Container(
//                           color: Colors.white.withOpacity(0.06)),
//                       errorWidget: (_, __, ___) => Container(
//                         color: Colors.white.withOpacity(0.06),
//                         child: const Icon(Icons.person,
//                             color: Colors.white38, size: 20),
//                       ),
//                     ),
//                   ),
//                 ),
//                 if ((av.price ?? 0) > 0)
//                   Padding(
//                     padding: const EdgeInsets.only(top: 4),
//                     child: ConstText(
//                       text: '${av.price}🪙',
//                       fontSize: 9,
//                       color: const Color(0xFFFFD700),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// // ── Gold Button ──
// class _GoldButton extends StatelessWidget {
//   final String label;
//   final bool isLoading;
//   final VoidCallback onTap;
//   const _GoldButton(
//       {required this.label,
//         required this.isLoading,
//         required this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: isLoading ? null : onTap,
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
//           ),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: const Color(0xFFFFD700).withOpacity(0.3),
//               blurRadius: 16,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Center(
//           child: isLoading
//               ? const SizedBox(
//               width: 22,
//               height: 22,
//               child: CircularProgressIndicator(
//                   color: Colors.black, strokeWidth: 2.5))
//               : ConstText(
//             text: label,
//             color: Colors.black,
//             fontSize: 15,
//             fontWeight: FontWeight.w900,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // ── Danger Button ──
// class _DangerButton extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final VoidCallback onTap;
//   const _DangerButton(
//       {required this.label, required this.icon, required this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         decoration: BoxDecoration(
//           color: Colors.red.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: Colors.red.withOpacity(0.35)),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: Colors.redAccent, size: 18),
//             const SizedBox(width: 8),
//             ConstText(
//               text: label,
//               color: Colors.redAccent,
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
