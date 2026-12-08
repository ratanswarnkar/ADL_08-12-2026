// // features/live_stream/widgets/video_pk_bottom_sheet.dart
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../../core/api/api_client.dart';
// import '../../party/models/live_users.dart';
// import '../../party/providers/live_pk_provider.dart';
// import '../../party/providers/live_stream_provider.dart';
// import '../../profile/providers/local_user_provider.dart';
//
// class VideoPkBottomSheet {
//   static void show(BuildContext context, {required String liveId}) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _VideoPkSheet(liveId: liveId),
//     );
//   }
// }
//
// class _VideoPkSheet extends ConsumerWidget {
//   final String liveId;
//   const _VideoPkSheet({required this.liveId});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final pkNotifier = ref.read(livePkProvider.notifier);
//
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFF1C1C2E),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           _buildDragHandle(),
//           _buildHeader(),
//           _buildRankCard(), // Aapka rank wala design yahan aayega
//           const SizedBox(height: 20),
//
//           // Bottom Action Buttons
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
//             child: Row(
//               children: [
//                 // Button 1: Choose Streamer (Open User List)
//                 Expanded(
//                   child: OutlinedButton(
//                     style: OutlinedButton.styleFrom(
//                       side: const BorderSide(color: Colors.orange, width: 1.5),
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.pop(context); // Pehli sheet band
//                       // 🔥 Fixed: Pass context and ref correctly
//                       _showChooseStreamerList(context);
//                     },
//                     child: const Text(
//                       'Choose a streamer',
//                       style: TextStyle(color: Colors.orange),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//
//                 // Button 2: Random Match
//                 Expanded(
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.orange,
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                     ),
//                     onPressed: () async {
//                       // Global Streams list se data uthayenge
//                       final allStreams = ref.read(liveStreamProvider);
//                       final localId = ref
//                           .read(localUserProvider)
//                           .value
//                           ?.id
//                           .toString();
//
//                       // Apne aap ko chhod kar baaki streamers filter karein
//                       final others = allStreams
//                           .where((s) => s.hostId.toString() != localId)
//                           .toList();
//
//                       if (others.isNotEmpty) {
//                         others.shuffle(); // Randomize
//                         final randomStreamer = others.first;
//
//                         // PK Request bhejein (hostId use kar rahe hain)
//                         final ok = await ref
//                             .read(livePkProvider.notifier)
//                             .requestPk(
//                               targetUserId: randomStreamer.hostId.toString(),
//                               durationSeconds: 300,
//                             );
//
//                         if (context.mounted) {
//                           Navigator.pop(context);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 ok
//                                     ? "Random PK request sent to ${randomStreamer.hostName}"
//                                     : "Failed to send request",
//                               ),
//                             ),
//                           );
//                         }
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text("No other streamers online for PK"),
//                           ),
//                         );
//                       }
//                     },
//                     child: const Text(
//                       'Random match',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Header, DragHandle and RankCard widgets same as your UI code...
//   Widget _buildDragHandle() => Container(
//     margin: const EdgeInsets.only(top: 10),
//     width: 40,
//     height: 4,
//     decoration: BoxDecoration(
//       color: Colors.white24,
//       borderRadius: BorderRadius.circular(10),
//     ),
//   );
//   Widget _buildHeader() => const Padding(
//     padding: EdgeInsets.all(18),
//     child: Text(
//       "Video PK Settings",
//       style: TextStyle(
//         color: Colors.white,
//         fontSize: 18,
//         fontWeight: FontWeight.bold,
//       ),
//     ),
//   );
//   Widget _buildRankCard() =>
//       Container(); // Add your rank progress card code here
// }
//
// Widget _buildDragHandle() => Container(
//   margin: const EdgeInsets.only(top: 10),
//   width: 40,
//   height: 4,
//   decoration: BoxDecoration(
//     color: Colors.white24,
//     borderRadius: BorderRadius.circular(10),
//   ),
// );
// void _showChooseStreamerList(BuildContext context) {
//   // Yahan se WidgetRef ref hata diya
//   showModalBottomSheet(
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (context) => Consumer(
//       // 🔥 Naya Consumer add kiya
//       builder: (context, ref, child) {
//         // 🔥 Yeh ref fresh hai aur safe hai
//         final List<LiveStream> allStreams = ref.watch(liveStreamProvider);
//         final localUserId = ref.read(localUserProvider).value?.id.toString();
//
//         final otherStreamers = allStreams.where((stream) {
//           return stream.hostId.toString() != localUserId;
//         }).toList();
//
//         return Container(
//           height: MediaQuery.of(context).size.height * 0.8,
//           decoration: const BoxDecoration(
//             color: Color(0xFF1C1C2E),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
//           ),
//           child: Column(
//             children: [
//               _buildDragHandle(),
//               const Padding(
//                 padding: EdgeInsets.all(18.0),
//                 child: Text(
//                   "Choose a Streamer",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               const Divider(color: Colors.white12),
//               Expanded(
//                 child: otherStreamers.isEmpty
//                     ? const Center(
//                         child: Text(
//                           "No streamers online",
//                           style: TextStyle(color: Colors.white54),
//                         ),
//                       )
//                     : ListView.builder(
//                         itemCount: otherStreamers.length,
//                         itemBuilder: (context, index) {
//                           final streamer = otherStreamers[index];
//                           return ListTile(
//                             leading: CircleAvatar(
//                               radius: 25,
//                               backgroundImage: NetworkImage(streamer.hostImage),
//                               backgroundColor: Colors.white10,
//                             ),
//                             title: Text(
//                               streamer.hostName,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             // trailing: ElevatedButton(
//                             //   style: ElevatedButton.styleFrom(
//                             //     backgroundColor: Colors.orange,
//                             //     shape: const StadiumBorder(),
//                             //   ),
//                             //   onPressed: () async {
//                             //     // 🔥 Is builder wali 'ref' ko use karein
//                             //     final pkNotifier = ref.read(
//                             //       livePkProvider.notifier,
//                             //     );
//                             //     final targetId = streamer.hostId.toString();
//                             //     final targetName = streamer.hostName;
//                             //
//                             //     final ok = await pkNotifier.requestPk(
//                             //       targetUserId: targetId,
//                             //       durationSeconds: 300,
//                             //     );
//                             //
//                             //     if (!context.mounted) return;
//                             //     Navigator.pop(context);
//                             //
//                             //     ScaffoldMessenger.of(context).showSnackBar(
//                             //       SnackBar(
//                             //         content: Text(
//                             //           ok
//                             //               ? "Invite sent to $targetName"
//                             //               : "Invite failed",
//                             //         ),
//                             //       ),
//                             //     );
//                             //   },
//                             //   child: const Text("Invite"),
//                             // ),
//                             trailing: ElevatedButton(
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.orange,
//                                 shape: const StadiumBorder(),
//                               ),
//                               onPressed: () async {
//                                 final pkNotifier = ref.read(
//                                   livePkProvider.notifier,
//                                 );
//                                 final targetId = streamer.hostId.toString();
//                                 final targetName = streamer.hostName;
//
//                                 // 1. PK Request bhejein (Timer aur backend record ke liye)
//                                 final ok = await pkNotifier.requestPk(
//                                   targetUserId: targetId,
//                                   durationSeconds: 300,
//                                 );
//
//                                 if (ok) {
//                                   // 2. 🔥 NEW: Socket Emit karein taaki opponent ko invitation popup mile
//                                   // Isse opponent ko pata chalega ki use PK join karni hai
//                                   ApiClient.instance.inviteUserToPk(
//                                     liveId: liveId.toString(),
//                                     invitedUserId: targetId,
//                                   );
//
//                                   if (!context.mounted) return;
//                                   Navigator.pop(context);
//
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                         "PK Invite sent to $targetName. Waiting for them to join...",
//                                       ),
//                                       backgroundColor: Colors.green,
//                                     ),
//                                   );
//                                 } else {
//                                   if (!context.mounted) return;
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                       content: Text("Invite failed"),
//                                       backgroundColor: Colors.red,
//                                     ),
//                                   );
//                                 }
//                               },
//                               child: const Text("Invite"),
//                             ),
//                           );
//                         },
//                       ),
//               ),
//             ],
//           ),
//         );
//       },
//     ),
//   );
// }
//
// // void _showChooseStreamerList(
// //   BuildContext context,
// //   WidgetRef ref,
// //   String liveId,
// // ) {
// //   // Global streamers list fetch karein
// //   final allLiveStreamers = ref
// //       .watch(liveStreamProvider.notifier)
// //       .currentLiveUsers;
// //   final localUserId = ref.read(localUserProvider).value?.id.toString();
// //
// //   final eligibleStreamers = allLiveStreamers.where((s) {
// //     final hId = s['hostId']?.toString();
// //     return hId != null && hId != localUserId;
// //   }).toList();
// //
// //   showModalBottomSheet(
// //     context: context,
// //     isScrollControlled: true,
// //     backgroundColor: Colors.transparent,
// //     builder: (context) => Container(
// //       height: MediaQuery.of(context).size.height * 0.8,
// //       decoration: const BoxDecoration(
// //         color: Color(0xFF1C1C2E),
// //         borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
// //       ),
// //       child: Column(
// //         children: [
// //           _buildDragHandle(), // Reusing handle
// //           const SizedBox(height: 12),
// //           const Text(
// //             "Invite Streamers for PK",
// //             style: TextStyle(
// //               color: Colors.white,
// //               fontSize: 18,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           const Divider(color: Colors.white12, height: 20),
// //           Expanded(
// //             child: eligibleStreamers.isEmpty
// //                 ? const Center(
// //                     child: Text(
// //                       "No other streamers online",
// //                       style: TextStyle(color: Colors.white54),
// //                     ),
// //                   )
// //                 : ListView.builder(
// //                     itemCount: eligibleStreamers.length,
// //                     itemBuilder: (context, index) {
// //                       final streamer = eligibleStreamers[index];
// //                       // Logs ke mutabiq keys: hostName, hostImage, hostId
// //                       final name = streamer['hostName'] ?? 'Unknown';
// //                       final image = streamer['hostImage'] ?? '';
// //                       final hId = streamer['hostId'].toString();
// //
// //                       return ListTile(
// //                         leading: CircleAvatar(
// //                           radius: 25,
// //                           backgroundImage: NetworkImage(image),
// //                           backgroundColor: Colors.white10,
// //                         ),
// //                         title: Text(
// //                           name,
// //                           style: const TextStyle(
// //                             color: Colors.white,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         subtitle: const Text(
// //                           "Online",
// //                           style: TextStyle(
// //                             color: Colors.greenAccent,
// //                             fontSize: 11,
// //                           ),
// //                         ),
// //                         trailing: ElevatedButton(
// //                           style: ElevatedButton.styleFrom(
// //                             backgroundColor: Colors.orange,
// //                             shape: const StadiumBorder(),
// //                             padding: const EdgeInsets.symmetric(horizontal: 20),
// //                           ),
// //                           onPressed: () async {
// //                             final ok = await ref
// //                                 .read(livePkProvider.notifier)
// //                                 .requestPk(
// //                                   targetUserId: hId,
// //                                   durationSeconds: 300,
// //                                 );
// //                             Navigator.pop(context);
// //                             ScaffoldMessenger.of(context).showSnackBar(
// //                               SnackBar(
// //                                 content: Text(
// //                                   ok ? "Invite sent to $name" : "Invite failed",
// //                                 ),
// //                               ),
// //                             );
// //                           },
// //                           child: const Text("Invite"),
// //                         ),
// //                       );
// //                     },
// //                   ),
// //           ),
// //         ],
// //       ),
// //     ),
// //   );
// // }
// features/live_stream/widgets/video_pk_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart'; // 🔥 Ensure this import is there
import '../../party/models/live_users.dart';
import '../../party/providers/live_pk_provider.dart';
import '../../party/providers/live_stream_provider.dart';
import '../../profile/providers/local_user_provider.dart';

class VideoPkBottomSheet {
  static void show(BuildContext context, {required String liveId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VideoPkSheet(liveId: liveId),
    );
  }
}

class _VideoPkSheet extends ConsumerWidget {
  final String liveId;
  const _VideoPkSheet({required this.liveId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              "Video PK Settings",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.orange, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // 🔥 Pass liveId here
                      _showChooseStreamerList(context, liveId);
                    },
                    child: const Text(
                      'Choose a streamer',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: () => _handleRandomMatch(context, ref, liveId),
                    child: const Text(
                      'Random match',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() => Container(
    margin: const EdgeInsets.only(top: 10),
    width: 40,
    height: 4,
    decoration: BoxDecoration(
      color: Colors.white24,
      borderRadius: BorderRadius.circular(10),
    ),
  );

  // 🔥 Random Match Logic
  Future<void> _handleRandomMatch(
    BuildContext context,
    WidgetRef ref,
    String liveId,
  ) async {
    final allStreams = ref.read(liveStreamProvider);
    final localId = ref.read(localUserProvider).value?.id.toString();
    final others = allStreams
        .where((s) => s.hostId.toString() != localId)
        .toList();

    if (others.isNotEmpty) {
      others.shuffle();
      final randomTarget = others.first;
      await ref
          .read(livePkProvider.notifier)
          .requestPk(
            targetUserId: randomTarget.hostId.toString(),
            targetLiveId: randomTarget.liveId,
            durationSeconds: 300,
          );
      Navigator.pop(context);
    }
  }
}

// 🔥 Corrected Function with liveId parameter
void _showChooseStreamerList(BuildContext context, String liveId) {
  // Home/live tab jaisi list — saare active live hosts
  ApiClient.instance.socketService.emitGetLiveStreams();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Consumer(
      builder: (context, ref, child) {
        final List<LiveStream> allStreams = ref.watch(liveStreamProvider);
        final localUserId = ref.read(localUserProvider).value?.id.toString();
        final otherStreamers = allStreams
            .where((s) => s.hostId.toString() != localUserId)
            .toList();

        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Color(0xFF1C1C2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              _buildDragHandleStatic(),
              const Padding(
                padding: EdgeInsets.all(18.0),
                child: Text(
                  "Choose a Streamer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(color: Colors.white12),
              Expanded(
                child: otherStreamers.isEmpty
                    ? const Center(
                        child: Text(
                          "No streamers online",
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: otherStreamers.length,
                        itemBuilder: (context, index) {
                          final streamer = otherStreamers[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(streamer.hostImage),
                            ),
                            title: Text(
                              streamer.hostName,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              'Live #${streamer.liveId}',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                shape: const StadiumBorder(),
                              ),
                              // onPressed: () async {
                              //   await ref
                              //       .read(livePkProvider.notifier)
                              //       .requestPk(
                              //         targetUserId: streamer.hostId.toString(),
                              //         durationSeconds: 300,
                              //       );
                              //   Navigator.pop(context);
                              // },
                              onPressed: () async {
                                // Purana pk:invite nahi chhedna hai
                                // Naya cross-room request call karna hai
                                final ok = await ref
                                    .read(livePkProvider.notifier)
                                    .requestPk(
                                      targetUserId: streamer.hostId.toString(),
                                      targetLiveId: streamer.liveId,
                                    );

                                if (context.mounted) {
                                  Navigator.pop(context); // Modal band karo
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ok
                                            ? 'Global PK Invite Sent!'
                                            : 'Failed to send',
                                      ),
                                    ),
                                  );
                                }
                              },

                              child: const Text("Invite"),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Widget _buildDragHandleStatic() => Container(
  margin: const EdgeInsets.only(top: 10),
  width: 40,
  height: 4,
  decoration: BoxDecoration(
    color: Colors.white24,
    borderRadius: BorderRadius.circular(10),
  ),
);
