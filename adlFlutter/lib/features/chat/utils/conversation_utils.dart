/// Utility functions for conversation management
class ConversationUtils {
  /// Generate a consistent conversation ID from two user IDs
  /// Uses sorted IDs to ensure same conversation ID regardless of order
  static String generateConversationId(int userId1, int userId2) {
    // Sort IDs to ensure consistent conversation ID
    final sortedIds = [userId1, userId2]..sort();
    return 'conv_${sortedIds[0]}_${sortedIds[1]}';
  }

  /// Extract user IDs from conversation ID
  static List<int>? extractUserIds(String conversationId) {
    try {
      // Format: conv_123_456
      final parts = conversationId.replaceFirst('conv_', '').split('_');
      if (parts.length == 2) {
        return [int.parse(parts[0]), int.parse(parts[1])];
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  /// Get the other participant's ID from conversation ID
  static int? getOtherParticipantId(String conversationId, int currentUserId) {
    final userIds = extractUserIds(conversationId);
    if (userIds == null || userIds.length != 2) return null;
    
    return userIds.first == currentUserId 
        ? userIds.last 
        : userIds.first;
  }
}
