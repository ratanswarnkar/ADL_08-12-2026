/// Parses room lock flag from API/socket JSON.
/// Accepts `is_locked`, `isLock`, `islock` as 1/0, true/false, or "1"/"true".
bool parseRoomIsLocked(Map<String, dynamic> json) {
  return _toBool(json['is_locked']) ||
      _toBool(json['isLock']) ||
      _toBool(json['islock']);
}

/// Parses room PIN/password from API/socket JSON.
/// Accepts `room_password`, `pin`, or `password` (string or number).
String? parseRoomPassword(Map<String, dynamic> json) {
  for (final key in const ['room_password', 'pin', 'password']) {
    final raw = json[key];
    if (raw == null) continue;
    final value = raw.toString().trim();
    if (value.isNotEmpty) return value;
  }
  return null;
}

bool _toBool(dynamic raw) {
  if (raw == null) return false;
  if (raw is bool) return raw;
  if (raw is num) return raw != 0;
  if (raw is String) {
    final normalized = raw.trim().toLowerCase();
    return normalized == '1' || normalized == 'true';
  }
  return false;
}
