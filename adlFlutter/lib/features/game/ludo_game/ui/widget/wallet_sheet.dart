// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:grandMastii/features/game/ludo_game/ui/widget/transaction_history_screen.dart';
// import 'package:intl/intl.dart' show DateFormat;
// import 'package:provider/provider.dart';
//
// import '../../res/const_text.dart';
// import '../provider/profile_provider.dart';
//
//
//
// class WalletScreen extends StatefulWidget {
//   const WalletScreen({super.key});
//
//   @override
//   State<WalletScreen> createState() => _WalletScreenState();
// }
//
// class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _animCtrl;
//   late Animation<double> _fadeAnim;
//
//   @override
//   void initState() {
//     super.initState();
//     _animCtrl = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 500));
//     _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
//     _animCtrl.forward();
//     // WidgetsBinding.instance.addPostFrameCallback((_) {
//     //   context.read<ProfileProvider>().fetchTransactionHistory(reset: true);
//     // });
//   }
//
//   @override
//   void dispose() {
//     _animCtrl.dispose();
//     super.dispose();
//   }
//
//   @override
//     Widget build(BuildContext context) {
//       return Scaffold(
//         backgroundColor: const Color(0xFF0D0D1A),
//         appBar: AppBar(
//           backgroundColor: const Color(0xFF0D0D1A),
//           elevation: 0,
//           leading: GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Container(
//               margin: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Icon(Icons.arrow_back_ios_new_rounded,
//                   color: Colors.white, size: 18),
//             ),
//           ),
//           title: const ConstText(
//             text: '💰 Wallet',
//             color: Colors.white,
//             fontSize: 18,
//             fontWeight: FontWeight.w900,
//           ),
//           actions: [
//             GestureDetector(
//               onTap: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                     builder: (_) => const TransactionHistoryScreen()),
//               ),
//               child: Container(
//                 margin: const EdgeInsets.all(8),
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.06),
//                   borderRadius: BorderRadius.circular(12),
//                   border:
//                   Border.all(color: Colors.white.withOpacity(0.12)),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.history_rounded,
//                         color: Colors.white.withOpacity(0.7), size: 14),
//                     const SizedBox(width: 5),
//                     ConstText(
//                       text: 'History',
//                       color: Colors.white.withOpacity(0.7),
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//         body: Consumer<ProfileProvider>(
//           builder: (ctx, profile, _) {
//             return FadeTransition(
//               opacity: _fadeAnim,
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ── Balance Cards Row ──
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _BalanceCard(
//                             emoji: '🪙',
//                             value: '${profile.coins}',
//                             label: 'Coins',
//                             color: const Color(0xFFFFD700),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _BalanceCard(
//                             emoji: '💵',
//                             value:
//                             '₹${profile.walletAmount.toStringAsFixed(2)}',
//                             label: 'Wallet',
//                             color: const Color(0xFF4CAF50),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 28),
//
//                     // ── Quick Actions ──
//                     _sectionLabel('QUICK ACTIONS'),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _ActionBtn(
//                             icon: Icons.add_rounded,
//                             label: 'Add Money',
//                             color: const Color(0xFF4CAF50),
//                             onTap: () => _showAddMoneySheet(context),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _ActionBtn(
//                             icon: Icons.account_balance_wallet_rounded,
//                             label: 'Withdraw',
//                             color: const Color(0xFF42A5F5),
//                             onTap: () => _showWithdrawSheet(context),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 28),
//
//                     // ── Buy Coins Packs ──
//                     _sectionLabel('BUY COINS'),
//                     const SizedBox(height: 12),
//
//                     if (profile.betLoading)
//                       const Center(
//                         child: Padding(
//                           padding: EdgeInsets.all(30),
//                           child: CircularProgressIndicator(
//                               color: Color(0xFFFFD700)),
//                         ),
//                       )
//                     else if (profile.getCoinsValueModel == null ||
//                         profile.getCoinsValueModel!.isEmpty)
//                       _EmptyState(
//                           icon: '📦', message: 'No packs available')
//                     else
//                       GridView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: profile.betValueModel!.length,
//                         gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 2,
//                           crossAxisSpacing: 12,
//                           mainAxisSpacing: 12,
//                           childAspectRatio: 1.6,
//                         ),
//                         itemBuilder: (_, i) {
//                           final pack = profile.getCoinsValueModel![i];
//                           final amount = pack.amount ?? "0";
//                           final coins = pack.coins?.toString() ?? "0";
//                           final emoji = pack.name ?? "🎁"; // 🔥 API emoji
//
//                           return _PackCard(
//                             emoji: emoji,
//                             coins: coins,        // 🔥 actual coins
//                             price: amount,       // 🔥 price
//                             onTap: () {
//                               HapticFeedback.lightImpact();
//                               _showBuyConfirm(context, amount, emoji);
//                             },
//                           );
//                         },
//                       ),
//
//                     const SizedBox(height: 28),
//
//                     // ── Recent Transactions preview ──
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         _sectionLabel('RECENT TRANSACTIONS'),
//                         GestureDetector(
//                           // onTap: () => Navigator.push(
//                           //   context,
//                           //   MaterialPageRoute(
//                           //       builder: (_) =>
//                           //       const TransactionHistoryScreen()),
//                           // ),
//                           child: const ConstText(
//                             text: 'See all →',
//                             color: Color(0xFFFFD700),
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     // Consumer<ProfileProvider>(
//                     //   builder: (_, provider, __) {
//                     //     // 1. Agar data load ho raha hai aur pehle se kuch nahi hai
//                     //     if (provider.txLoading && provider.transactionHistory == null) {
//                     //       return const Center(
//                     //         child: Padding(
//                     //           padding: EdgeInsets.all(20),
//                     //           child: CircularProgressIndicator(color: Color(0xFFFFD700), strokeWidth: 2),
//                     //         ),
//                     //       );
//                     //     }
//                     //
//                     //     // 2. Recent 4 transactions nikalna
//                     //     final fullList = provider.transactionHistory?.transactions ?? [];
//                     //     final recentList = fullList.take(4).toList(); // Sirf top 4 data lega
//                     //
//                     //     // 3. Agar list empty hai
//                     //     if (recentList.isEmpty) {
//                     //       return const _EmptyState(icon: '📋', message: 'No recent transactions');
//                     //     }
//                     //
//                     //     // 4. Recent Transactions List
//                     //     // return ListView.separated(
//                     //     //   shrinkWrap: true, // Zaroori hai kyunki ye ScrollView ke andar hai
//                     //     //   physics: const NeverScrollableScrollPhysics(), // Scroll parent sambhalega
//                     //     //   itemCount: recentList.length,
//                     //     //   separatorBuilder: (_, __) => const SizedBox(height: 10),
//                     //     //   itemBuilder: (_, i) {
//                     //     //     final tx = recentList[i];
//                     //     //     return ModernTxCard(
//                     //     //       title: tx.title ?? "Game Update",
//                     //     //       subtitle: tx.subtitle ?? "Ludo Match",
//                     //     //       amount: tx.amount?.toString() ?? "0",
//                     //     //       amountType: tx.amountType ?? "amount",
//                     //     //       time: tx.createdAt != null
//                     //     //           ? DateFormat('dd MMM, hh:mm a').format(tx.createdAt!)
//                     //     //           : "",
//                     //     //       isCredit: tx.type == "credit" || tx.type == "win",
//                     //     //       type: tx.type ?? "",
//                     //     //     );
//                     //     //   },
//                     //     // );
//                     //   },
//                     // ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     }
//
//   Widget _sectionLabel(String text) => ConstText(
//     text: text,
//     color: Colors.white.withOpacity(0.4),
//     fontSize: 11,
//     fontWeight: FontWeight.w900,
//     letterSpacing: 1.8,
//   );
//
//   void _showBuyConfirm(BuildContext ctx, String amount, String emoji) {
//     showModalBottomSheet(
//       context: ctx,
//       backgroundColor: Colors.transparent,
//       builder: (_) => Container(
//         padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
//         decoration: const BoxDecoration(
//           color: Color(0xFF1A1A2E),
//           borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(2)),
//             ),
//             const SizedBox(height: 24),
//             Text(emoji, style: const TextStyle(fontSize: 48)),
//             const SizedBox(height: 12),
//             ConstText(
//               text: '$amount Coins',
//               color: const Color(0xFFFFD700),
//               fontSize: 28,
//               fontWeight: FontWeight.w900,
//             ),
//             const SizedBox(height: 6),
//             ConstText(
//               text: 'for ₹$amount',
//               color: Colors.white.withOpacity(0.5),
//               fontSize: 14,
//             ),
//             const SizedBox(height: 24),
//             GestureDetector(
//               onTap: () {
//                 Navigator.pop(ctx);
//                 // TODO: call buy API
//               },
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 15),
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                       colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: const Center(
//                   child: ConstText(
//                     text: 'Buy Now',
//                     color: Colors.black,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showAddMoneySheet(BuildContext ctx) {
//     showModalBottomSheet(
//       context: ctx,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => Padding(
//         padding: EdgeInsets.only(
//             bottom: MediaQuery.of(ctx).viewInsets.bottom),
//         child: Container(
//           padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
//           decoration: const BoxDecoration(
//             color: Color(0xFF1A1A2E),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(2))),
//               const SizedBox(height: 20),
//               const ConstText(
//                 text: 'Add Money',
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w900,
//               ),
//               const SizedBox(height: 20),
//               TextField(
//                 keyboardType: TextInputType.number,
//                 style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 24,
//                     fontWeight: FontWeight.w800),
//                 textAlign: TextAlign.center,
//                 decoration: InputDecoration(
//                   hintText: '₹ Enter amount',
//                   hintStyle: TextStyle(
//                       color: Colors.white.withOpacity(0.3), fontSize: 18),
//                   filled: true,
//                   fillColor: Colors.white.withOpacity(0.06),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               GestureDetector(
//                 onTap: () {
//                   Navigator.pop(ctx);
//                   // TODO: call add money API
//                 },
//                 child: Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF4CAF50),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: const Center(
//                     child: ConstText(
//                       text: 'Proceed',
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w900,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showWithdrawSheet(BuildContext ctx) {
//     showModalBottomSheet(
//       context: ctx,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => Padding(
//         padding: EdgeInsets.only(
//             bottom: MediaQuery.of(ctx).viewInsets.bottom),
//         child: Container(
//           padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
//           decoration: const BoxDecoration(
//             color: Color(0xFF1A1A2E),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(2))),
//               const SizedBox(height: 20),
//               const ConstText(
//                 text: 'Withdraw Money',
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w900,
//               ),
//               const SizedBox(height: 20),
//               TextField(
//                 keyboardType: TextInputType.number,
//                 style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 24,
//                     fontWeight: FontWeight.w800),
//                 textAlign: TextAlign.center,
//                 decoration: InputDecoration(
//                   hintText: '₹ Enter amount',
//                   hintStyle: TextStyle(
//                       color: Colors.white.withOpacity(0.3), fontSize: 18),
//                   filled: true,
//                   fillColor: Colors.white.withOpacity(0.06),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               GestureDetector(
//                 onTap: () {
//                   Navigator.pop(ctx);
//                   // TODO: call withdraw API
//                 },
//                 child: Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(vertical: 15),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF42A5F5),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: const Center(
//                     child: ConstText(
//                       text: 'Withdraw',
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w900,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // ── Balance Card ──
// class _BalanceCard extends StatelessWidget {
//   final String emoji, value, label;
//   final Color color;
//   const _BalanceCard(
//       {required this.emoji,
//         required this.value,
//         required this.label,
//         required this.color});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.25)),
//       ),
//       child: Column(
//         children: [
//           Text(emoji, style: const TextStyle(fontSize: 28)),
//           const SizedBox(height: 8),
//           ConstText(
//             text: value,
//             color: color,
//             fontSize: 22,
//             fontWeight: FontWeight.w900,
//           ),
//           const SizedBox(height: 4),
//           ConstText(
//             text: label,
//             color: Colors.white.withOpacity(0.45),
//             fontSize: 12,
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Action Button ──
// class _ActionBtn extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final Color color;
//   final VoidCallback onTap;
//   const _ActionBtn(
//       {required this.icon,
//         required this.label,
//         required this.color,
//         required this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: color.withOpacity(0.3)),
//         ),
//         child: Column(
//           children: [
//             Icon(icon, color: color, size: 26),
//             const SizedBox(height: 6),
//             ConstText(
//               text: label,
//               color: Colors.white.withOpacity(0.8),
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ── Pack Card ──
// class _PackCard extends StatelessWidget {
//   final String emoji, coins, price;
//   final VoidCallback onTap;
//   const _PackCard(
//       {required this.emoji,
//         required this.coins,
//         required this.price,
//         required this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.05),
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: Colors.white.withOpacity(0.1)),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(emoji, style: const TextStyle(fontSize: 24)),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ConstText(
//                   text: '$coins 🪙',
//                   color: const Color(0xFFFFD700),
//                   fontSize: 15,
//                   fontWeight: FontWeight.w900,
//                 ),
//                 ConstText(
//                   text: '₹$price',
//                   color: Colors.white.withOpacity(0.5),
//                   fontSize: 12,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ── Empty State ──
// class _EmptyState extends StatelessWidget {
//   final String icon, message;
//   const _EmptyState({required this.icon, required this.message});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 28),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.03),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.06)),
//       ),
//       child: Column(
//         children: [
//           Text(icon, style: const TextStyle(fontSize: 32)),
//           const SizedBox(height: 8),
//           ConstText(
//             text: message,
//             color: Colors.white.withOpacity(0.35),
//             fontSize: 13,
//           ),
//         ],
//       ),
//     );
//   }
// }
