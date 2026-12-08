/// Extracts agency id from an in-app agency invite message.
/// Format: "🆔 Agency ID: 8"
int? extractAgencyIdFromInviteMessage(String content) {
  final match = RegExp(r'🆔\s*Agency ID:\s*(\d+)').firstMatch(content);
  final raw = match?.group(1)?.trim();
  if (raw == null || raw.isEmpty) return null;
  return int.tryParse(raw);
}

String? extractAgencyNameFromInviteMessage(String content) {
  final match = RegExp(r'Agency:\s*([^\n]+)').firstMatch(content);
  final name = match?.group(1)?.trim();
  return (name != null && name.isNotEmpty) ? name : null;
}

String? extractAgencyCodeFromInviteMessage(String content) {
  final match = RegExp(r'📋\s*Code:\s*([^\n]+)').firstMatch(content);
  final code = match?.group(1)?.trim();
  return (code != null && code.isNotEmpty) ? code : null;
}

bool isAgencyInviteMessage(String content) {
  if (extractAgencyIdFromInviteMessage(content) == null) return false;
  final lower = content.toLowerCase();
  return lower.contains('agency invite') ||
      lower.contains('agency id:') ||
      lower.contains('join the agency');
}
