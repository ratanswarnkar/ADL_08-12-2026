/// Types of messages supported in the chat system
enum MessageType {
  /// Plain text message
  text,
  
  /// Image message
  image,
  
  /// Video message
  video,
  
  /// Audio/voice message
  audio,
  
  /// File/document message
  file,
  
  /// Location message
  location,
  
  /// System message (e.g., user joined, left)
  system,
  
  /// Reply to another message
  reply,
}

extension MessageTypeExtension on MessageType {
  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.video:
        return 'video';
      case MessageType.audio:
        return 'audio';
      case MessageType.file:
        return 'file';
      case MessageType.location:
        return 'location';
      case MessageType.system:
        return 'system';
      case MessageType.reply:
        return 'reply';
    }
  }

  static MessageType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'text':
        return MessageType.text;
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'audio':
        return MessageType.audio;
      case 'file':
        return MessageType.file;
      case 'location':
        return MessageType.location;
      case 'system':
        return MessageType.system;
      case 'reply':
        return MessageType.reply;
      default:
        return MessageType.text;
    }
  }
}
