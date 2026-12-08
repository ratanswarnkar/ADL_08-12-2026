// Example: How to use the Simple YouTube Player in your voice party

import 'package:flutter/material.dart';
import 'widgets/simple_youtube_player.dart';
import 'models/youtube_video.dart';

class VoicePartyWithYouTube extends StatefulWidget {
  const VoicePartyWithYouTube({super.key});

  @override
  State<VoicePartyWithYouTube> createState() => _VoicePartyWithYouTubeState();
}

class _VoicePartyWithYouTubeState extends State<VoicePartyWithYouTube> {
  YouTubeVideo? _currentVideo;
  bool _showPlayer = false;

  void _playVideo(YouTubeVideo video) {
    setState(() {
      _currentVideo = video;
      _showPlayer = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Your existing voice party UI
          const Center(child: Text('Voice Party Content')),

          // YouTube player overlay (when video is playing)
          if (_showPlayer && _currentVideo != null)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha:0.8),
                child: Center(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: 250,
                    child: SimpleYouTubePlayer(
                      video: _currentVideo!,
                      autoPlay: true,
                      onClose: () => setState(() => _showPlayer = false),
                    ),
                  ),
                ),
              ),
            ),

          // Floating button to start video
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {
                // Example: Play a video
                final video = YouTubeVideo(
                  id: 'dQw4w9WgXcQ',
                  title: 'Never Gonna Give You Up',
                  thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
                  channelName: 'Rick Astley',
                  duration: const Duration(minutes: 3, seconds: 33),
                );
                _playVideo(video);
              },
              child: const Icon(Icons.play_arrow),
            ),
          ),
        ],
      ),
    );
  }
}

/*
USAGE:

1. Import the player:
   import 'package:grandMastii/features/youtube_player/widgets/simple_youtube_player.dart';
   import 'package:grandMastii/features/youtube_player/models/youtube_video.dart';

2. Create a YouTubeVideo object:
   final video = YouTubeVideo(
     id: 'VIDEO_ID_HERE',
     title: 'Video Title',
     thumbnailUrl: 'https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg',
     channelName: 'Channel Name',
     duration: Duration(minutes: 3, seconds: 30),
   );

3. Use the SimpleYouTubePlayer widget:
   SimpleYouTubePlayer(
     video: video,
     autoPlay: true, // or false
     onClose: () => print('Player closed'),
   );

4. That's it! The player will show YouTube's native controls and play the video.
*/
