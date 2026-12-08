import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/youtube_video.dart';

class YouTubeIFramePlayer extends StatefulWidget {
  final YouTubeVideo video;
  final bool autoPlay;
  final Function(String event, dynamic data)? onPlayerEvent;
  final VoidCallback? onClose;

  const YouTubeIFramePlayer({
    super.key,
    required this.video,
    this.autoPlay = false,
    this.onPlayerEvent,
    this.onClose,
  });

  @override
  State<YouTubeIFramePlayer> createState() => _YouTubeIFramePlayerState();
}

class _YouTubeIFramePlayerState extends State<YouTubeIFramePlayer> {
  late final WebViewController _controller;
  bool _isPlayerReady = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'YouTubePlayer',
        onMessageReceived: _onJavaScriptMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            print('YouTube IFrame player loaded: $url');
            _injectYouTubeAPI();
          },
        ),
      )
      ..loadHtmlString(_getHtmlContent());
  }

  String _getHtmlContent() {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            body {
                margin: 0;
                padding: 0;
                background: #000;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                overflow: hidden;
            }
            #player {
                width: 100vw;
                height: 100vh;
            }
        </style>
    </head>
    <body>
        <div id="player"></div>

        <script src="https://www.youtube.com/iframe_api"></script>

        <script>
            var player;
            var isPlayerReady = false;

            function onYouTubeIframeAPIReady() {
                player = new YT.Player('player', {
                    videoId: '${widget.video.id}',
                    playerVars: {
                        autoplay: ${widget.autoPlay ? 1 : 0},
                        controls: 1,
                        disablekb: 0,
                        enablejsapi: 1,
                        fs: 1,
                        iv_load_policy: 3,
                        modestbranding: 1,
                        playsinline: 1,
                        rel: 0,
                        showinfo: 0
                    },
                    events: {
                        onReady: onPlayerReady,
                        onStateChange: onPlayerStateChange,
                        onError: onPlayerError
                    }
                });
            }

            function onPlayerReady(event) {
                isPlayerReady = true;
                YouTubePlayer.postMessage(JSON.stringify({
                    event: 'ready',
                    data: { duration: player.getDuration() }
                }));
            }

            function onPlayerStateChange(event) {
                var state = event.data;
                var stateName = '';
                switch(state) {
                    case YT.PlayerState.UNSTARTED:
                        stateName = 'unstarted';
                        break;
                    case YT.PlayerState.ENDED:
                        stateName = 'ended';
                        break;
                    case YT.PlayerState.PLAYING:
                        stateName = 'playing';
                        break;
                    case YT.PlayerState.PAUSED:
                        stateName = 'paused';
                        break;
                    case YT.PlayerState.BUFFERING:
                        stateName = 'buffering';
                        break;
                    case YT.PlayerState.CUED:
                        stateName = 'cued';
                        break;
                }

                YouTubePlayer.postMessage(JSON.stringify({
                    event: 'stateChange',
                    data: {
                        state: stateName,
                        currentTime: player.getCurrentTime(),
                        duration: player.getDuration()
                    }
                }));
            }

            function onPlayerError(event) {
                YouTubePlayer.postMessage(JSON.stringify({
                    event: 'error',
                    data: { errorCode: event.data }
                }));
            }

            // Control functions for external use
            function playVideo() {
                if (player && isPlayerReady) {
                    player.playVideo();
                }
            }

            function pauseVideo() {
                if (player && isPlayerReady) {
                    player.pauseVideo();
                }
            }

            function seekTo(seconds) {
                if (player && isPlayerReady) {
                    player.seekTo(seconds, true);
                }
            }

            function loadVideo(videoId) {
                if (player && isPlayerReady) {
                    player.loadVideoById(videoId);
                }
            }

            function getCurrentTime() {
                if (player && isPlayerReady) {
                    return player.getCurrentTime();
                }
                return 0;
            }

            function getDuration() {
                if (player && isPlayerReady) {
                    return player.getDuration();
                }
                return 0;
            }

            function getPlayerState() {
                if (player && isPlayerReady) {
                    var state = player.getPlayerState();
                    switch(state) {
                        case YT.PlayerState.UNSTARTED: return 'unstarted';
                        case YT.PlayerState.ENDED: return 'ended';
                        case YT.PlayerState.PLAYING: return 'playing';
                        case YT.PlayerState.PAUSED: return 'paused';
                        case YT.PlayerState.BUFFERING: return 'buffering';
                        case YT.PlayerState.CUED: return 'cued';
                        default: return 'unknown';
                    }
                }
                return 'unknown';
            }

            // Make functions available globally
            window.playVideo = playVideo;
            window.pauseVideo = pauseVideo;
            window.seekTo = seekTo;
            window.loadVideo = loadVideo;
            window.getCurrentTime = getCurrentTime;
            window.getDuration = getDuration;
            window.getPlayerState = getPlayerState;
        </script>
    </body>
    </html>
    ''';
  }

  void _injectYouTubeAPI() {
    // YouTube API is already loaded in HTML
    print('YouTube IFrame API ready');
  }

  void _onJavaScriptMessage(JavaScriptMessage message) {
    try {
      final data = jsonDecode(message.message);
      final event = data['event'];
      final eventData = data['data'];

      print('YouTube Player Event: $event, Data: $eventData');

      if (widget.onPlayerEvent != null) {
        widget.onPlayerEvent!(event, eventData);
      }

      if (event == 'ready') {
        setState(() {
          _isPlayerReady = true;
        });
      }
    } catch (e) {
      print('Error parsing YouTube player message: $e');
    }
  }

  // Public methods to control the player
  Future<void> play() async {
    if (_isPlayerReady) {
      await _controller.runJavaScript('playVideo();');
    }
  }

  Future<void> pause() async {
    if (_isPlayerReady) {
      await _controller.runJavaScript('pauseVideo();');
    }
  }

  Future<void> seekTo(double seconds) async {
    if (_isPlayerReady) {
      await _controller.runJavaScript('seekTo($seconds);');
    }
  }

  Future<void> loadVideo(String videoId) async {
    if (_isPlayerReady) {
      await _controller.runJavaScript('loadVideo("$videoId");');
    }
  }

  Future<double> getCurrentTime() async {
    if (_isPlayerReady) {
      final result = await _controller.runJavaScriptReturningResult('getCurrentTime();');
      return double.tryParse(result.toString()) ?? 0.0;
    }
    return 0.0;
  }

  Future<double> getDuration() async {
    if (_isPlayerReady) {
      final result = await _controller.runJavaScriptReturningResult('getDuration();');
      return double.tryParse(result.toString()) ?? 0.0;
    }
    return 0.0;
  }

  Future<String> getPlayerState() async {
    if (_isPlayerReady) {
      final result = await _controller.runJavaScriptReturningResult('getPlayerState();');
      return result.toString().replaceAll('"', '');
    }
    return 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (!_isPlayerReady)
              Container(
                color: Colors.black.withValues(alpha:0.8),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text(
                        'Loading YouTube Player...',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            if (widget.onClose != null)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                  onPressed: widget.onClose,
                ),
              ),
            if (_isPlayerReady)
              Positioned(
                bottom: 8,
                left: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha:0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.video.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
