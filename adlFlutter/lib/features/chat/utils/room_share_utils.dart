/// Extracts room code from GrandMastii room share message content.
/// Format: "🔑 Code: XXX" or "🔑 Code: XXX\n"
String? extractRoomCodeFromShareMessage(String content) {
  final match = RegExp(r'🔑\s*Code:\s*([^\n]+)').firstMatch(content);
  final code = match?.group(1)?.trim();
  return (code != null && code.isNotEmpty) ? code : null;
}

/// Returns true if message content looks like a room share (contains room code pattern).
bool isRoomShareMessage(String content) {
  return extractRoomCodeFromShareMessage(content) != null;
}
