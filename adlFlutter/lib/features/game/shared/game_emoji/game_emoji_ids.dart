/// Normalizes user ids so `203`, `user_203`, and int forms resolve to the same anchor.
class GameEmojiIds {
  GameEmojiIds._();

  static String? normalize(String? raw) {
    final id = (raw ?? '').trim();
    if (id.isEmpty) return null;
    if (id.startsWith('seat_') || id.startsWith('placeholder_')) {
      return null;
    }
    if (id.contains('_')) {
      final last = id.split('_').last.trim();
      if (last.isNotEmpty && int.tryParse(last) != null) return last;
    }
    final n = int.tryParse(id);
    if (n != null) return n.toString();
    return id;
  }

  static bool matches(String? a, String? b) {
    final na = normalize(a);
    final nb = normalize(b);
    if (na == null || nb == null) return false;
    return na == nb;
  }

  static List<String> lookupKeys(String? raw) {
    final id = (raw ?? '').trim();
    if (id.isEmpty) return const [];
    final keys = <String>{id};
    final normalized = normalize(id);
    if (normalized != null) keys.add(normalized);
    if (id.contains('_')) {
      final last = id.split('_').last.trim();
      if (last.isNotEmpty) keys.add(last);
    }
    return keys.toList();
  }
}
