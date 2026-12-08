import 'dart:io';

class RecordedAudio {
  const RecordedAudio({
    required this.path,
    required this.duration,
    required this.bytes,
    required this.recordedAt,
  });

  final String path;
  final Duration duration;
  final int bytes;
  final DateTime recordedAt;

  String get fileName => path.split('/').last;

  double get sizeInMB => bytes / (1024 * 1024);

  static Future<RecordedAudio> fromFile({
    required String path,
    required Duration duration,
  }) async {
    final file = File(path);
    final size = await file.length();
    return RecordedAudio(
      path: path,
      duration: duration,
      bytes: size,
      recordedAt: DateTime.now(),
    );
  }
}

