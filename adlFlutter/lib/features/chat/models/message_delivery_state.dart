/// Message delivery states for reliable message tracking
enum MessageDeliveryState {
  /// Message is being sent (pending)
  sending,
  
  /// Message has been sent to server
  sent,
  
  /// Message has been delivered to recipient's device
  delivered,
  
  /// Message has been read by recipient
  read,
  
  /// Message failed to send
  failed,
}

extension MessageDeliveryStateExtension on MessageDeliveryState {
  String get value {
    switch (this) {
      case MessageDeliveryState.sending:
        return 'sending';
      case MessageDeliveryState.sent:
        return 'sent';
      case MessageDeliveryState.delivered:
        return 'delivered';
      case MessageDeliveryState.read:
        return 'read';
      case MessageDeliveryState.failed:
        return 'failed';
    }
  }

  static MessageDeliveryState fromString(String value) {
    switch (value.toLowerCase()) {
      case 'sending':
        return MessageDeliveryState.sending;
      case 'sent':
        return MessageDeliveryState.sent;
      case 'delivered':
        return MessageDeliveryState.delivered;
      case 'read':
        return MessageDeliveryState.read;
      case 'failed':
        return MessageDeliveryState.failed;
      default:
        return MessageDeliveryState.sending;
    }
  }
}
