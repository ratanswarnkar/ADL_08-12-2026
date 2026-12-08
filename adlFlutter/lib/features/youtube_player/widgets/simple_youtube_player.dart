import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/youtube_video.dart';

class SimpleYouTubePlayer extends StatefulWidget {
  final YouTubeVideo video;
  final bool autoPlay;
  final VoidCallback? onClose;

  const SimpleYouTubePlayer({
    super.key,
    required this.video,
    this.autoPlay = false,
    this.onClose,
  });

  @override
  State<SimpleYouTubePlayer> createState() => _SimpleYouTubePlayerState();
}

class _SimpleYouTubePlayerState extends State<SimpleYouTubePlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  void _initializePlayer() {
    _controller = YoutubePlayerController(
      initialVideoId: widget.video.id,
      flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        showLiveFullscreenButton: true,
        enableCaption: false,
        forceHD: false,
        hideControls: true,
        controlsVisibleAtStart: false,
        startAt: 0,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadiusGeometry.circular(10),
      child: Container(
        height: ScreenSize.height/5,
        child: YoutubePlayer(
          controller: _controller,
          // showVideoProgressIndicator: true,
          // progressIndicatorColor: Colors.red,
          progressColors: const ProgressBarColors(
            playedColor: Colors.red,
            handleColor: Colors.redAccent,
          ),
          onReady: () {
            print('YouTube player is ready for video: ${widget.video.id}');
          },
          onEnded: (metaData) {
            print('Video ended: ${metaData.title}');
          },
        ),
      ),
    );
    //   Container(
    //   width: double.infinity,
    //   height: 250,
    //   // decoration: BoxDecoration(
    //   //   borderRadius: BorderRadius.circular(12),
    //   //   boxShadow: [
    //   //     BoxShadow(
    //   //       color: Colors.black.withValues(alpha:0.3),
    //   //       blurRadius: 8,
    //   //       offset: const Offset(0, 4),
    //   //     ),
    //   //   ],
    //   // ),
    //   child: ClipRRect(
    //     borderRadius: BorderRadius.circular(12),
    //     child: Stack(
    //       children: [
    //         YoutubePlayer(
    //           controller: _controller,
    //           showVideoProgressIndicator: true,
    //           progressIndicatorColor: Colors.red,
    //           progressColors: const ProgressBarColors(
    //             playedColor: Colors.red,
    //             handleColor: Colors.redAccent,
    //           ),
    //           onReady: () {
    //             print('YouTube player is ready for video: ${widget.video.id}');
    //           },
    //           onEnded: (metaData) {
    //             print('Video ended: ${metaData.title}');
    //           },
    //         ),
    //         if (widget.onClose != null)
    //           Positioned(
    //             top: 8,
    //             right: 8,
    //             child: IconButton(
    //               icon: const Icon(
    //                 Icons.close,
    //                 color: Colors.white,
    //                 size: 20,
    //               ),
    //               onPressed: widget.onClose,
    //             ),
    //           ),
    //       ],
    //     ),
    //   ),
    // );
  }
}
