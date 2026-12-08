import 'package:flutter/material.dart';

import 'audio_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioService _audio = AudioService.instance;

  bool get bgMusicEnabled => _audio.bgMusicEnabled;
  bool get soundEnabled => _audio.soundEnabled;

  Future<void> toggleBgMusic() async {
    // await _audio.toggleBgMusic();
    AudioService.instance.toggleBgMusic(); // async chalne do

    notifyListeners(); // 🔥 UI update
  }

  Future<void> toggleSound() async {
    await _audio.toggleSound();
    notifyListeners(); // 🔥 UI update
  }

  void playButton() {
    _audio.playButtonSound();
  }
}
