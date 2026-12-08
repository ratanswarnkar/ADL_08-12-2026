// import 'package:flutter/material.dart';
// import 'package:ludo_game/ludo_game/online/service/agora_service.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter/services.dart';
//
//
//
// class VoiceCallTestScreen extends StatefulWidget {
//   const VoiceCallTestScreen({super.key});
//
//   @override
//   State<VoiceCallTestScreen> createState() => _VoiceCallTestScreenState();
// }
//
// class _VoiceCallTestScreenState extends State<VoiceCallTestScreen>
//     with TickerProviderStateMixin {
//
//   static const String _roomCode = 'LUDO777';
//
//   final _nameCtrl = TextEditingController();
//
//   // Pulse per seat
//   late final List<AnimationController> _pulse;
//   late final List<Animation<double>>   _pulseAnim;
//
//   // Join button loading
//   bool _joining = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _pulse = List.generate(4, (i) => AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..repeat(reverse: true));
//
//     _pulseAnim = _pulse.map((c) =>
//         CurvedAnimation(parent: c, curve: Curves.easeInOut),
//     ).toList();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<VoiceProvider>().init();
//     });
//   }
//
//   @override
//   void dispose() {
//     for (final c in _pulse) {
//       c.dispose();
//     }
//     _nameCtrl.dispose();
//     super.dispose();
//   }
//
//   // ── JOIN ──
//   Future<void> _join() async {
//     final name = _nameCtrl.text.trim();
//     if (name.isEmpty) { _snack('Please enter your name'); return; }
//
//     final voice = context.read<VoiceProvider>();
//     if (voice.isRoomFull) { _snack('Room is full (4/4)'); return; }
//
//     setState(() => _joining = true);
//
//     final error = await voice.joinVoice(
//       roomCode:   _roomCode,
//       playerName: name,
//     );
//
//     setState(() => _joining = false);
//
//     if (error != null) _snack(error);
//   }
//
//   // ── LEAVE ──
//   Future<void> _leave() async {
//     final confirm = await _confirmDialog(
//       title:   'Leave Voice Chat?',
//       message: 'You will be disconnected from the voice channel.',
//       confirm: 'Leave',
//       danger:  true,
//     );
//     if (confirm != true) return;
//     await context.read<VoiceProvider>().leaveVoice();
//   }
//
//   Future<bool?> _confirmDialog({
//     required String title,
//     required String message,
//     required String confirm,
//     bool danger = false,
//   }) => showDialog<bool>(
//     context: context,
//     barrierColor: Colors.black87,
//     builder: (_) => Dialog(
//       backgroundColor: const Color(0xFF13131F),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 56, height: 56,
//               decoration: BoxDecoration(
//                 color: (danger ? Colors.red : Colors.blue).withOpacity(0.12),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 danger ? Icons.call_end_rounded : Icons.info_outline_rounded,
//                 color: danger ? Colors.redAccent : Colors.blueAccent,
//                 size: 26,
//               ),
//             ),
//             const SizedBox(height: 16),
//             Text(title,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 17,
//                   fontWeight: FontWeight.w800,
//                 )),
//             const SizedBox(height: 8),
//             Text(message,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.5),
//                   fontSize: 13,
//                   height: 1.5,
//                 )),
//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () => Navigator.pop(context, false),
//                     child: Container(
//                       height: 46,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.06),
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       alignment: Alignment.center,
//                       child: const Text('Cancel',
//                           style: TextStyle(color: Colors.white70,
//                               fontWeight: FontWeight.w600)),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () => Navigator.pop(context, true),
//                     child: Container(
//                       height: 46,
//                       decoration: BoxDecoration(
//                         color: danger
//                             ? Colors.redAccent.withOpacity(0.85)
//                             : Colors.blueAccent.withOpacity(0.85),
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       alignment: Alignment.center,
//                       child: Text(confirm,
//                           style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w800)),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
//
//   void _snack(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//       content: Text(msg),
//       backgroundColor: const Color(0xFF1E1E30),
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//     ));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final voice = context.watch<VoiceProvider>();
//
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: SystemUiOverlayStyle.light,
//       child: Scaffold(
//         backgroundColor: const Color(0xFF080812),
//         body: SafeArea(
//           child: Column(
//             children: [
//               _header(voice),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
//                   child: Column(
//                     children: [
//                       // ── Join panel ──
//                       if (!voice.isJoined) ...[
//                         _joinPanel(voice),
//                         const SizedBox(height: 24),
//                       ],
//
//                       // ── Room info ──
//                       _roomInfo(voice),
//                       const SizedBox(height: 20),
//
//                       // ── 2x2 Grid ──
//                       _grid(voice),
//
//                       const SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//
//               // ── Controls ──
//               if (voice.isJoined) _controls(voice),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ══════════════════════════════════
//   // HEADER
//   // ══════════════════════════════════
//   Widget _header(VoiceProvider voice) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.03),
//         border: Border(
//           bottom: BorderSide(color: Colors.white.withOpacity(0.07)),
//         ),
//       ),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Container(
//               width: 38, height: 38,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.07),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(Icons.arrow_back_ios_new_rounded,
//                   color: Colors.white70, size: 15),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Voice Chat',
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w800)),
//                 Text(
//                   '${voice.playersMap.length}/4 in channel',
//                   style: TextStyle(
//                       color: Colors.white.withOpacity(0.35), fontSize: 11),
//                 ),
//               ],
//             ),
//           ),
//
//           // LIVE badge
//           if (voice.isJoined)
//             _liveBadge(),
//         ],
//       ),
//     );
//   }
//
//   Widget _liveBadge() {
//     return TweenAnimationBuilder<double>(
//       tween: Tween(begin: 0, end: 1),
//       duration: const Duration(milliseconds: 400),
//       builder: (_, v, child) => Opacity(opacity: v, child: child),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//         decoration: BoxDecoration(
//           color: Colors.green.withOpacity(0.12),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//               color: Colors.green.withOpacity(0.35), width: 1),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _pulseDot(Colors.green),
//             const SizedBox(width: 5),
//             const Text('LIVE',
//                 style: TextStyle(
//                   color: Colors.green,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 1.2,
//                 )),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _pulseDot(Color color) {
//     return TweenAnimationBuilder<double>(
//       tween: Tween(begin: 0.4, end: 1),
//       duration: const Duration(milliseconds: 800),
//       builder: (_, v, __) => Container(
//         width: 6, height: 6,
//         decoration: BoxDecoration(
//           color: color.withOpacity(v),
//           shape: BoxShape.circle,
//         ),
//       ),
//     );
//   }
//
//   // ══════════════════════════════════
//   // JOIN PANEL
//   // ══════════════════════════════════
//   Widget _joinPanel(VoiceProvider voice) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.04),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 36, height: 36,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF6366F1).withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.mic_rounded,
//                     color: Color(0xFF818CF8), size: 18),
//               ),
//               const SizedBox(width: 12),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Join Voice Channel',
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700)),
//                   Text('Room: $_roomCode',
//                       style: TextStyle(
//                           color: Colors.white.withOpacity(0.35),
//                           fontSize: 11)),
//                 ],
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 16),
//
//           // Name field
//           TextField(
//             controller: _nameCtrl,
//             style: const TextStyle(
//                 color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
//             decoration: InputDecoration(
//               hintText: 'Enter your name...',
//               hintStyle: TextStyle(
//                   color: Colors.white.withOpacity(0.2), fontSize: 14),
//               prefixIcon: Icon(Icons.person_rounded,
//                   color: Colors.white.withOpacity(0.3), size: 18),
//               filled:    true,
//               fillColor: Colors.white.withOpacity(0.05),
//               border:    OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide: BorderSide.none,
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide: const BorderSide(
//                     color: Color(0xFF6366F1), width: 1.5),
//               ),
//               contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 16, vertical: 14),
//             ),
//           ),
//
//           const SizedBox(height: 14),
//
//           // Seat info
//           Container(
//             padding: const EdgeInsets.symmetric(
//                 horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.03),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.event_seat_rounded,
//                     color: Colors.white.withOpacity(0.3), size: 14),
//                 const SizedBox(width: 8),
//                 Text(
//                   voice.isRoomFull
//                       ? 'Room full (4/4)'
//                       : 'Auto seat: ${voice.nextAvailableSeat()}  •  ${voice.playersMap.length}/4 joined',
//                   style: TextStyle(
//                     color: voice.isRoomFull
//                         ? Colors.redAccent.withOpacity(0.8)
//                         : Colors.white.withOpacity(0.35),
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           const SizedBox(height: 14),
//
//           // Join button
//           GestureDetector(
//             onTap: (_joining || voice.isRoomFull) ? null : _join,
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 200),
//               height: 50,
//               decoration: BoxDecoration(
//                 gradient: (_joining || voice.isRoomFull)
//                     ? null
//                     : const LinearGradient(
//                   colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
//                 ),
//                 color: (_joining || voice.isRoomFull)
//                     ? Colors.white.withOpacity(0.06)
//                     : null,
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               alignment: Alignment.center,
//               child: _joining
//                   ? const SizedBox(
//                 width: 20, height: 20,
//                 child: CircularProgressIndicator(
//                     color: Colors.white, strokeWidth: 2),
//               )
//                   : const Text('Join Voice',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
//                   )),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ══════════════════════════════════
//   // ROOM INFO BAR
//   // ══════════════════════════════════
//   Widget _roomInfo(VoiceProvider voice) {
//     return Row(
//       children: [
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.symmetric(
//                 horizontal: 14, vertical: 10),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.04),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                   color: Colors.white.withOpacity(0.07)),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.meeting_room_rounded,
//                     color: Colors.white.withOpacity(0.3), size: 14),
//                 const SizedBox(width: 8),
//                 Text('Room  ',
//                     style: TextStyle(
//                         color: Colors.white.withOpacity(0.35),
//                         fontSize: 12)),
//                 Text(_roomCode,
//                     style: const TextStyle(
//                       color: Color(0xFFFFD700),
//                       fontSize: 13,
//                       fontWeight: FontWeight.w800,
//                       letterSpacing: 1.5,
//                     )),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(width: 10),
//         // Connected count
//         Container(
//           padding: const EdgeInsets.symmetric(
//               horizontal: 14, vertical: 10),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.04),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//                 color: Colors.white.withOpacity(0.07)),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.people_rounded,
//                   color: voice.playersMap.isNotEmpty
//                       ? Colors.green
//                       : Colors.white.withOpacity(0.3),
//                   size: 14),
//               const SizedBox(width: 6),
//               Text('${voice.playersMap.length}/4',
//                   style: TextStyle(
//                     color: voice.playersMap.isNotEmpty
//                         ? Colors.white
//                         : Colors.white.withOpacity(0.4),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w700,
//                   )),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ══════════════════════════════════
//   // 2x2 GRID
//   // ══════════════════════════════════
//   Widget _grid(VoiceProvider voice) {
//     return GridView.builder(
//       physics:     const NeverScrollableScrollPhysics(),
//       shrinkWrap:  true,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount:   2,
//         crossAxisSpacing: 14,
//         mainAxisSpacing:  14,
//         childAspectRatio: 0.85,
//       ),
//       itemCount: 4,
//       itemBuilder: (_, i) => _playerCard(voice, i),
//     );
//   }
//
//   Widget _playerCard(VoiceProvider voice, int seat) {
//     final player     = voice.getPlayer(seat);
//     final isMe       = voice.mySeat == seat;
//     final isInCall   = player != null;
//     final isSpeaking = voice.isSpeaking(seat);
//     final isMuted    = player?.isMuted ?? false;
//     final color      = VoiceProvider.seatColors[seat];
//
//     return AnimatedBuilder(
//       animation: _pulseAnim[seat],
//       builder: (_, __) {
//         final pulse = isSpeaking ? _pulseAnim[seat].value : 0.0;
//
//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//           decoration: BoxDecoration(
//             color: isInCall
//                 ? color.withOpacity(0.07)
//                 : Colors.white.withOpacity(0.025),
//             borderRadius: BorderRadius.circular(22),
//             border: Border.all(
//               color: isSpeaking
//                   ? color.withOpacity(0.5 + pulse * 0.4)
//                   : isInCall
//                   ? color.withOpacity(0.22)
//                   : Colors.white.withOpacity(0.06),
//               width: isSpeaking ? 2 : 1.2,
//             ),
//             boxShadow: isSpeaking
//                 ? [
//               BoxShadow(
//                 color: color.withOpacity(0.12 + pulse * 0.12),
//                 blurRadius:   24 + pulse * 12,
//                 spreadRadius: 1,
//               ),
//             ]
//                 : null,
//           ),
//           padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // ── Avatar ──
//               Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   // Outer pulse ring
//                   if (isSpeaking)
//                     AnimatedContainer(
//                       duration: const Duration(milliseconds: 100),
//                       width:  72 + pulse * 12,
//                       height: 72 + pulse * 12,
//                       decoration: BoxDecoration(
//                         shape:  BoxShape.circle,
//                         border: Border.all(
//                           color: color.withOpacity(0.18 + pulse * 0.22),
//                           width: 1.5,
//                         ),
//                       ),
//                     ),
//
//                   // Avatar circle
//                   AnimatedContainer(
//                     duration: const Duration(milliseconds: 300),
//                     width:  isInCall ? 62 : 54,
//                     height: isInCall ? 62 : 54,
//                     decoration: BoxDecoration(
//                       color:  isInCall
//                           ? color.withOpacity(0.18)
//                           : Colors.white.withOpacity(0.04),
//                       shape:  BoxShape.circle,
//                       border: Border.all(
//                         color: isInCall
//                             ? color.withOpacity(0.45)
//                             : Colors.white.withOpacity(0.1),
//                         width: isMe ? 2.5 : 1.5,
//                       ),
//                     ),
//                     child: Center(
//                       child: isInCall
//                           ? Text(
//                         player.name.isNotEmpty
//                             ? player.name[0].toUpperCase()
//                             : '?',
//                         style: TextStyle(
//                           color:      color,
//                           fontSize:   22,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       )
//                           : Icon(
//                         Icons.person_outline_rounded,
//                         color: Colors.white.withOpacity(0.15),
//                         size:  22,
//                       ),
//                     ),
//                   ),
//
//                   // Mic badge
//                   if (isInCall)
//                     Positioned(
//                       bottom: isSpeaking ? 4 : 0,
//                       right:  isSpeaking ? 4 : 0,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 200),
//                         width:  20, height: 20,
//                         decoration: BoxDecoration(
//                           color: isMuted
//                               ? Colors.redAccent
//                               : isSpeaking
//                               ? Colors.green
//                               : const Color(0xFF1A1A2E),
//                           shape:  BoxShape.circle,
//                           border: Border.all(
//                               color: const Color(0xFF080812),
//                               width: 2),
//                         ),
//                         child: Icon(
//                           isMuted
//                               ? Icons.mic_off_rounded
//                               : isSpeaking
//                               ? Icons.graphic_eq_rounded
//                               : Icons.mic_rounded,
//                           size:  9,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//
//               const SizedBox(height: 12),
//
//               // ── Name ──
//               AnimatedDefaultTextStyle(
//                 duration: const Duration(milliseconds: 200),
//                 style: TextStyle(
//                   color: isInCall
//                       ? Colors.white
//                       : Colors.white.withOpacity(0.18),
//                   fontSize:   13,
//                   fontWeight: FontWeight.w700,
//                 ),
//                 child: Text(
//                   isInCall ? player.name : 'Empty',
//                   maxLines:  1,
//                   overflow:  TextOverflow.ellipsis,
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//
//               const SizedBox(height: 4),
//
//               // ── Status ──
//               Text(
//                 isInCall
//                     ? isMuted
//                     ? '🔇 Muted'
//                     : isSpeaking
//                     ? '🎙 Speaking...'
//                     : '🎧 In call'
//                     : '⏳ Waiting',
//                 style: TextStyle(
//                   color: isInCall
//                       ? isMuted
//                       ? Colors.redAccent.withOpacity(0.75)
//                       : isSpeaking
//                       ? Colors.green.withOpacity(0.9)
//                       : Colors.white.withOpacity(0.3)
//                       : Colors.white.withOpacity(0.12),
//                   fontSize: 10,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//
//               // ── Seat + You badge ──
//               const SizedBox(height: 8),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Seat number
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 7, vertical: 2),
//                     decoration: BoxDecoration(
//                       color:        color.withOpacity(isInCall ? 0.12 : 0.06),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text('Seat $seat',
//                         style: TextStyle(
//                           color:      color.withOpacity(isInCall ? 0.9 : 0.35),
//                           fontSize:   9,
//                           fontWeight: FontWeight.w700,
//                         )),
//                   ),
//
//                   // You badge
//                   if (isMe) ...[
//                     const SizedBox(width: 5),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 7, vertical: 2),
//                       decoration: BoxDecoration(
//                         color:        color.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(6),
//                         border: Border.all(
//                             color: color.withOpacity(0.4), width: 1),
//                       ),
//                       child: Text('You',
//                           style: TextStyle(
//                             color:      color,
//                             fontSize:   9,
//                             fontWeight: FontWeight.w800,
//                           )),
//                     ),
//                   ],
//                 ],
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   // ══════════════════════════════════
//   // CONTROLS
//   // ══════════════════════════════════
//   Widget _controls(VoiceProvider voice) {
//     return Container(
//       padding: EdgeInsets.fromLTRB(
//           28, 16, 28, MediaQuery.of(context).padding.bottom + 16),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0D0D1A),
//         border: Border(
//           top: BorderSide(color: Colors.white.withOpacity(0.07)),
//         ),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _ctrlBtn(
//             icon:  voice.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
//             label: voice.isMuted ? 'Unmute' : 'Mute',
//             color: voice.isMuted ? Colors.redAccent : Colors.green,
//             onTap: voice.toggleMute,
//           ),
//           _ctrlBtn(
//             icon:  Icons.volume_up_rounded,
//             label: 'Speaker',
//             color: const Color(0xFF818CF8),
//             onTap: () => _snack('Speaker: setEnableSpeakerphone()'),
//           ),
//           // Leave — bigger
//           GestureDetector(
//             onTap: _leave,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 62, height: 62,
//                   decoration: BoxDecoration(
//                     color:  Colors.redAccent.withOpacity(0.9),
//                     shape:  BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color:      Colors.redAccent.withOpacity(0.35),
//                         blurRadius: 16,
//                         spreadRadius: 1,
//                       ),
//                     ],
//                   ),
//                   child: const Icon(Icons.call_end_rounded,
//                       color: Colors.white, size: 26),
//                 ),
//                 const SizedBox(height: 6),
//                 Text('Leave',
//                     style: TextStyle(
//                       color:      Colors.redAccent.withOpacity(0.8),
//                       fontSize:   10,
//                       fontWeight: FontWeight.w700,
//                     )),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _ctrlBtn({
//     required IconData     icon,
//     required String       label,
//     required Color        color,
//     required VoidCallback onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 52, height: 52,
//           decoration: BoxDecoration(
//             color:  color.withOpacity(0.12),
//             shape:  BoxShape.circle,
//             border: Border.all(
//                 color: color.withOpacity(0.3), width: 1.2),
//           ),
//           child: Icon(icon, color: color, size: 22),
//         ),
//         const SizedBox(height: 6),
//         Text(label,
//             style: TextStyle(
//               color:      Colors.white.withOpacity(0.4),
//               fontSize:   10,
//               fontWeight: FontWeight.w600,
//             )),
//       ],
//     ),
//   );
// }
