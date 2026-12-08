// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../provider/profile_provider.dart';
//
//
// class TransactionHistoryScreen extends StatefulWidget {
//   const TransactionHistoryScreen({super.key});
//
//   @override
//   State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
// }
//
// class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
//   final _scrollCtrl = ScrollController();
//
//   @override
//   void initState() {
//     super.initState();
//     _scrollCtrl.addListener(_onScroll);
//   }
//
//   void _onScroll() {
//     if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent * 0.8) {
//       context.read<ProfileProvider>().fetchTransactionHistory();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0F0F1E),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           'TRANSACTIONS',
//           style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.2),
//         ),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: RadialGradient(
//             center: Alignment.topLeft,
//             radius: 1.5,
//             colors: [const Color(0xFF1A1A35), const Color(0xFF0F0F1E)],
//           ),
//         ),
//         child: Consumer<ProfileProvider>(
//           builder: (_, provider, __) {
//             if (provider.txLoading && provider.transactionHistory == null) {
//               return const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)));
//             }
//
//             final list = provider.transactionHistory?.transactions ?? [];
//
//             if (list.isEmpty && !provider.txLoading) {
//               return _buildEmptyState();
//             }
//
//             return RefreshIndicator(
//               color: const Color(0xFFFFD700),
//               onRefresh: () => context.read<ProfileProvider>().fetchTransactionHistory(reset: true),
//               child: ListView.separated(
//                 controller: _scrollCtrl,
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                 itemCount: list.length + (provider.txHasMore ? 1 : 0),
//                 separatorBuilder: (_, __) => const SizedBox(height: 12),
//                 itemBuilder: (_, i) {
//                   if (i == list.length) {
//                     return const Center(
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: CircularProgressIndicator(color: Color(0xFFFFD700), strokeWidth: 2),
//                       ),
//                     );
//                   }
//
//                   final tx = list[i];
//                   return ModernTxCard(
//                     title: tx.title ?? "Game Update",
//                     subtitle: tx.subtitle ?? "Ludo Match",
//                     amount: tx.amount?.toString() ?? "0",
//                     amountType: tx.amountType ?? "amount",
//                     time: tx.createdAt != null
//                         ? DateFormat('dd MMM yyyy • hh:mm a').format(tx.createdAt!)
//                         : "",
//                     isCredit: tx.type == "credit" || tx.type == "win",
//                     type: tx.type ?? "",
//                   );
//                 },
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.history_rounded, size: 80, color: Colors.white.withOpacity(0.05)),
//           const SizedBox(height: 16),
//           Text("NO RECENT ACTIVITY", style: TextStyle(color: Colors.white.withOpacity(0.3), letterSpacing: 1.5, fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }
// }
//
// class ModernTxCard extends StatelessWidget {
//   final String title, subtitle, amount, time, type, amountType;
//   final bool isCredit;
//
//   const ModernTxCard({
//     required this.title, required this.subtitle, required this.amount,
//     required this.time, required this.isCredit, required this.type, required this.amountType,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isCoin = amountType == "coins";
//     final Color themeColor = isCoin
//         ? const Color(0xFFFFD700)
//         : (isCredit ? const Color(0xFF00FF88) : const Color(0xFFFF4B4B));
//
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.03)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.white.withOpacity(0.1)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Row(
//           children: [
//             Container(
//               height: 50, width: 50,
//               decoration: BoxDecoration(
//                 color: themeColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(color: themeColor.withOpacity(0.2)),
//               ),
//               child: Icon(_getIcon(type), color: themeColor, size: 24),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 4),
//                   Text(time, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
//                 ],
//               ),
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Row(
//                   children: [
//                     if (isCoin) const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 14),
//                     const SizedBox(width: 4),
//                     Text(
//                       "${isCredit ? '+' : '-'} ${!isCoin ? '₹' : ''}$amount",
//                       style: TextStyle(color: themeColor, fontSize: 17, fontWeight: FontWeight.w900),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 10, fontWeight: FontWeight.bold)),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   IconData _getIcon(String type) {
//     switch (type.toLowerCase()) {
//       case 'win': return Icons.emoji_events_rounded;
//       case 'lose': return Icons.close_rounded;
//       case 'credit': return Icons.add_circle_outline_rounded;
//       case 'debit': return Icons.remove_circle_outline_rounded;
//       default: return Icons.account_balance_wallet_rounded;
//     }
//   }
// }
