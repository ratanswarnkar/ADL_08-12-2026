import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:state_notifier/state_notifier.dart';

enum AudioRecorderStatus {
  idle,
  recording,
  recorded,
  permissionDenied,
  error,
}

class AudioRecorderState {
  const AudioRecorderState({
    this.status = AudioRecorderStatus.idle,
    this.duration = Duration.zero,
    this.filePath,
    this.errorMessage,
  });

  final AudioRecorderStatus status;
  final Duration duration;
  final String? filePath;
  final String? errorMessage;

  bool get isRecording => status == AudioRecorderStatus.recording;
  bool get hasRecording => status == AudioRecorderStatus.recorded;

  AudioRecorderState copyWith({
    AudioRecorderStatus? status,
    Duration? duration,
    String? filePath,
    String? errorMessage,
  }) {
    return AudioRecorderState(
      status: status ?? this.status,
      duration: duration ?? this.duration,
      filePath: filePath ?? this.filePath,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AudioRecorderController extends StateNotifier<AudioRecorderState> {
  AudioRecorderController() : super(const AudioRecorderState());

  final AudioRecorder _recorder = AudioRecorder();
  Timer? _ticker;
  DateTime? _recordingStartedAt;

  static const Duration _maxDuration = Duration(seconds: 30);

  Future<void> startRecording() async {
    if (state.isRecording) return;

    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      state = state.copyWith(status: AudioRecorderStatus.permissionDenied);
      return;
    }

    final directory = await getTemporaryDirectory();
    final filePath = p.join(
      directory.path,
      'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
    );

    state = state.copyWith(
      status: AudioRecorderStatus.recording,
      duration: Duration.zero,
      filePath: filePath,
      errorMessage: null,
    );

    _recordingStartedAt = DateTime.now();

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: filePath,
    );

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) async {
      final start = _recordingStartedAt;
      if (start == null || !mounted) return;
      final duration = DateTime.now().difference(start);
      state = state.copyWith(duration: duration);
      if (duration >= _maxDuration && state.isRecording) {
        await stopRecording();
      }
    });
  }

  Future<String?> stopRecording() async {
    if (!state.isRecording) return state.filePath;

    final path = await _recorder.stop();
    _ticker?.cancel();

    final duration = _recordingStartedAt != null
        ? DateTime.now().difference(_recordingStartedAt!)
        : state.duration;
    _recordingStartedAt = null;

    final resultPath = path ?? state.filePath;
    if (resultPath == null) {
      state = state.copyWith(
        status: AudioRecorderStatus.error,
        errorMessage: 'Recording failed',
      );
      return null;
    }

    state = state.copyWith(
      status: AudioRecorderStatus.recorded,
      filePath: resultPath,
      duration: duration,
    );

    return resultPath;
  }

  Future<void> cancelRecording() async {
    if (state.isRecording) {
      await _recorder.cancel();
    } else {
      await _recorder.stop();
    }
    _ticker?.cancel();
    _recordingStartedAt = null;
    if (state.filePath != null) {
      final file = File(state.filePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    state = const AudioRecorderState();
  }

  Future<void> reset({bool deleteFile = true}) async {
    if (state.isRecording) {
      await _recorder.stop();
    }
    _ticker?.cancel();
    _recordingStartedAt = null;
    if (deleteFile && state.filePath != null) {
      final file = File(state.filePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    state = const AudioRecorderState();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }
}

final audioRecorderProvider =
    StateNotifierProvider.autoDispose<AudioRecorderController, AudioRecorderState>(
  (ref) => AudioRecorderController(),
);

