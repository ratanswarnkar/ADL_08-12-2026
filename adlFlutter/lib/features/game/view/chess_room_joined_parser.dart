import 'dart:convert';

Map<String, dynamic> flattenChessRoomJoinedPayload(dynamic data) {
  if (data == null) return {};
  if (data is String) {
    final t = data.trim();
    if ((t.startsWith('{') && t.endsWith('}')) ||
        (t.startsWith('[') && t.endsWith(']'))) {
      try {
        return flattenChessRoomJoinedPayload(jsonDecode(t));
      } catch (_) {}
    }
    return {};
  }
  if (data is! Map) return {};

  var m = Map<String, dynamic>.from(data);

  void mergeIn(Map<String, dynamic> src) {
    for (final e in src.entries) {
      if (e.value == null) continue;
      final k = e.key;
      final existing = m[k];
      if (k == 'players') {
        final inc = e.value;
        if (existing == null) {
          m[k] = inc;
        } else if (existing is List &&
            existing.isEmpty &&
            inc is List &&
            inc.isNotEmpty) {
          m[k] = inc;
        }
        continue;
      }
      if (existing == null) m[k] = e.value;
    }
  }

  for (final key in [
    'data',
    'state',
    'payload',
    'result',
    'response',
    'body',
  ]) {
    final inner = m[key];
    if (inner is Map) mergeIn(Map<String, dynamic>.from(inner));
  }

  for (final key in ['game', 'chess', 'chessRoom', 'room']) {
    final inner = m[key];
    if (inner is Map) mergeIn(Map<String, dynamic>.from(inner));
  }

  final rid =
      m['roomId'] ??
      m['room_id'] ??
      m['code'] ??
      m['chessRoomId'] ??
      m['chess_room_id'];
  if (rid != null) m['roomId'] = rid.toString();

  final tp =
      m['turnPlayerId'] ??
      m['turn_player_id'] ??
      m['currentTurnUserId'] ??
      m['current_turn_user_id'];
  if (tp != null) m['turnPlayerId'] = tp.toString();

  _coerceBoolKey(m, 'isWhiteTurn');

  dynamic plist =
      m['players'] ?? m['playerList'] ?? m['player_list'] ?? m['chessPlayers'];
  if (plist is String) {
    try {
      plist = jsonDecode(plist);
    } catch (_) {
      plist = null;
    }
  }
  m['players'] = _normalizeChessPlayersList(plist);

  return m;
}

List<Map<String, dynamic>> _normalizeChessPlayersList(dynamic raw) {
  if (raw == null) return [];
  if (raw is! List) return [];
  final out = <Map<String, dynamic>>[];
  for (final e in raw) {
    if (e is Map) {
      out.add(normalizeChessPlayerMap(Map<String, dynamic>.from(e)));
    }
  }
  return out;
}

Map<String, dynamic> normalizeChessPlayerMap(Map<String, dynamic> p) {
  final o = Map<String, dynamic>.from(p);

  final nested =
      o['user'] ??
      o['User'] ??
      o['player'] ??
      o['profile'] ??
      o['member'] ??
      o['member_info'];
  if (nested is Map) {
    final u = Map<String, dynamic>.from(nested);
    o['userId'] = _firstNonEmptyStr([
      o['userId'],
      o['user_id'],
      o['id'],
      u['userId'],
      u['user_id'],
      u['id'],
    ]);
    o['name'] = _firstNonEmptyStr([
      o['name'],
      o['user_name'],
      o['username'],
      o['full_name'],
      u['name'],
      u['user_name'],
      u['username'],
    ]);
    o['avatarUrl'] = _firstNonEmptyStr([
      o['avatarUrl'],
      o['avatar_url'],
      o['avatar'],
      o['profile_image'],
      u['avatarUrl'],
      u['avatar_url'],
      u['avatar'],
    ]);
  } else {
    o['userId'] = _firstNonEmptyStr([o['userId'], o['user_id'], o['id']]);
    o['name'] = _firstNonEmptyStr([
      o['name'],
      o['user_name'],
      o['username'],
      o['full_name'],
    ]);
    o['avatarUrl'] = _firstNonEmptyStr([
      o['avatarUrl'],
      o['avatar_url'],
      o['avatar'],
      o['profile_image'],
    ]);
  }

  _coerceBoolKey(o, 'isWhite');

  return o;
}

void _coerceBoolKey(Map<String, dynamic> m, String key) {
  if (!m.containsKey(key)) return;
  final v = m[key];
  if (v is bool) return;
  if (v is num) {
    m[key] = v != 0;
    return;
  }
  final s = v?.toString().toLowerCase();
  if (s == 'true' || s == '1') m[key] = true;
  if (s == 'false' || s == '0') m[key] = false;
}

String? _firstNonEmptyStr(List<dynamic> values) {
  for (final v in values) {
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isEmpty) continue;
    return s;
  }
  return null;
}
