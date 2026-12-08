import 'package:flutter/material.dart';
import '../models/youtube_video.dart';
import '../widgets/simple_youtube_player.dart';

class SimplePlayerTestScreen extends StatefulWidget {
  const SimplePlayerTestScreen({super.key});

  @override
  State<SimplePlayerTestScreen> createState() => _SimplePlayerTestScreenState();
}

class _SimplePlayerTestScreenState extends State<SimplePlayerTestScreen> {
  final List<YouTubeVideo> _videos = [
    YouTubeVideo(
      id: '5jxOSWgUgX0',
      title: 'Sample Video 1',
      thumbnailUrl: 'https://img.youtube.com/vi/5jxOSWgUgX0/maxresdefault.jpg',
      channelName: 'Unknown Channel',
      duration: const Duration(minutes: 3, seconds: 0),
    ),
    YouTubeVideo(
      id: 'wBtpBy_043o',
      title: 'Sample Video 2',
      thumbnailUrl: 'https://img.youtube.com/vi/dsU7suOjiTU/maxresdefault.jpg',
      channelName: 'Unknown Channel',
      duration: const Duration(minutes: 3, seconds: 0),
    ),
    YouTubeVideo(
      id: 'dQw4w9WgXcQ',
      title: 'Never Gonna Give You Up',
      thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
      channelName: 'Rick Astley',
      duration: const Duration(minutes: 3, seconds: 33),
    ),
    YouTubeVideo(
      id: '9bZkp7q19f0',
      title: 'PSY - GANGNAM STYLE',
      thumbnailUrl: 'https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg',
      channelName: 'officialpsy',
      duration: const Duration(minutes: 4, seconds: 13),
    ),
  ];

  int _currentVideoIndex = 0;
  bool _showPlayer = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple YouTube Player'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simple YouTube Player View',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'This is just the player view - no controls, no sync, just YouTube playback.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Video selection
            Wrap(
              spacing: 8,
              children: _videos.asMap().entries.map((entry) {
                final index = entry.key;
                final video = entry.value;
                return ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _currentVideoIndex = index;
                      _showPlayer = true;
                    });
                  },
                  child: Text(
                    video.title.length > 20
                        ? '${video.title.substring(0, 20)}...'
                        : video.title,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Player area
            if (_showPlayer)
              Expanded(
                child: SimpleYouTubePlayer(
                  video: _videos[_currentVideoIndex],
                  autoPlay: true,
                  onClose: () => setState(() => _showPlayer = false),
                ),
              )
            else
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text(
                      'Tap a video above to load the YouTube player',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
