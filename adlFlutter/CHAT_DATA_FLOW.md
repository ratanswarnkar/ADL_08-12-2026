# Chat Data Flow & Architecture

## Overview
The chat system uses a **local-first architecture** where the UI always reads from the local SQLite database, and socket/API updates work in the background to keep the database synchronized.

## Key Principle
**UI → Local DB → Socket/API (Background Sync)**

The UI never directly uses socket or API data. All data flows through the local database.

---

## Data Flow Diagrams

### 1. Initial Load (App Start)
```
User opens chat screen
    ↓
ChatProvider._initialize()
    ↓
Load messages from local DB (instant)
    ↓
Display messages in UI
    ↓
Connect socket & join conversation (background)
    ↓
Socket sends previous_messages event
    ↓
Save to local DB
    ↓
UI updates automatically (watching local DB)
```

### 2. Sending a Message
```
User types and sends message
    ↓
ChatProvider.sendMessage()
    ↓
Create message with "sending" state
    ↓
Save to local DB immediately (optimistic update)
    ↓
UI shows message with "sending" indicator
    ↓
Send via socket to server
    ↓
Server processes and broadcasts back
    ↓
Receive own message back (acknowledgment)
    ↓
Update message in local DB with server ID & "sent" state
    ↓
UI updates to show "sent" indicator
```

### 3. Receiving a Message
```
Other user sends message
    ↓
Server broadcasts to conversation room
    ↓
Socket receives receive_message event
    ↓
ChatProvider._handleNewMessage()
    ↓
Save message to local DB
    ↓
Update conversation metadata in local DB
    ↓
UI updates automatically (watching provider)
    ↓
Mark as read (if user is viewing)
    ↓
Send read receipt via socket
    ↓
Update message delivery_state in local DB
```

### 4. App Restart
```
User closes and reopens app
    ↓
ChatProvider._initialize()
    ↓
Load ALL messages from local DB
    ↓
Display in UI (no loading delay)
    ↓
Connect socket in background
    ↓
Socket syncs any missed messages
    ↓
Save new messages to local DB
    ↓
UI updates with new messages
```

---

## Database Schema

### Messages Table
```sql
CREATE TABLE messages (
  id TEXT PRIMARY KEY,
  conversation_id TEXT NOT NULL,
  sender_id INTEGER NOT NULL,
  recipient_id INTEGER NOT NULL,
  content TEXT NOT NULL,
  type TEXT NOT NULL,
  delivery_state TEXT NOT NULL,  -- 'sending', 'sent', 'delivered', 'read', 'failed'
  timestamp TEXT NOT NULL,
  media_url TEXT,
  reply_to_message_id TEXT,
  metadata TEXT,
  delivered_at TEXT,
  read_at TEXT,
  is_read INTEGER DEFAULT 0,
  created_at TEXT NOT NULL
)
```

### Conversations Table
```sql
CREATE TABLE conversations (
  id TEXT PRIMARY KEY,
  participant1_id INTEGER NOT NULL,
  participant2_id INTEGER NOT NULL,
  last_message_id TEXT,
  last_message_text TEXT,
  last_message_at TEXT,
  unread_count INTEGER DEFAULT 0,
  is_archived INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  metadata TEXT  -- JSON: includes other_participant details
)
```

---

## Code Flow

### ChatProvider (State Management)

#### Initialization
```dart
_initialize() {
  // 1. Load from local DB (instant)
  final messages = await _repository.getMessages(_conversationId);
  state = state.copyWith(messages: messages);
  
  // 2. Connect socket (background)
  await _socketService.connect(userId: _currentUserId);
  
  // 3. Setup listeners (before joining)
  _setupSocketListeners();
  
  // 4. Join conversation room
  await _socketService.joinConversation(_conversationId, _currentUserId);
  
  // 5. Sync with server (background)
  _syncWithServer();
}
```

#### Handling New Messages
```dart
_handleNewMessage(ChatMessage message) {
  // Check if it's our own message (acknowledgment)
  if (message.senderId == _currentUserId) {
    // Update local message with server's ID
    _repository.saveMessageLocally(message);
    // Update UI state
    state = state.copyWith(messages: updatedMessages);
    return;
  }
  
  // It's a message from someone else
  // 1. Save to local DB
  _repository.saveMessageLocally(message);
  
  // 2. Update conversation metadata
  _repository.updateConversationMetadata(_conversationId, {
    'last_message_id': message.id,
    'last_message_text': message.content,
    'last_message_at': message.timestamp,
  });
  
  // 3. Update conversation list
  _updateConversationInList(message);
  
  // 4. Update UI state
  state = state.copyWith(messages: [...state.messages, message]);
  
  // 5. Mark as read if viewing
  if (message.recipientId == _currentUserId) {
    _socketService.markMessagesAsRead(_conversationId, [message.id], _currentUserId);
  }
}
```

### ChatRepository (Data Layer)

#### Get Messages (Local-First)
```dart
Future<List<ChatMessage>> getMessages(String conversationId) async {
  // ALWAYS load from local DB first
  final localMessages = await _localDataSource.getMessages(conversationId);
  
  // Return local data immediately
  // Socket handles real-time updates
  return localMessages;
}
```

#### Save Message
```dart
Future<void> saveMessageLocally(ChatMessage message) async {
  await _localDataSource.saveMessage(message);
}
```

### ChatLocalDataSource (SQLite)

#### Save Message
```dart
Future<void> saveMessage(ChatMessage message) async {
  final db = await _db;
  await db.insert(
    'messages',
    message.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace, // Upsert
  );
}
```

#### Get Messages
```dart
Future<List<ChatMessage>> getMessages(String conversationId) async {
  final db = await _db;
  final maps = await db.query(
    'messages',
    where: 'conversation_id = ?',
    whereArgs: [conversationId],
    orderBy: 'timestamp DESC',
    limit: 50,
  );
  return maps.map((map) => ChatMessage.fromMap(map)).toList().reversed.toList();
}
```

---

## Socket Events

### Outgoing (Client → Server)
- `join_conversation` - Join conversation room
- `send_message` - Send new message
- `mark_messages_read` - Mark messages as read
- `typing` - Send typing indicator
- `stop_typing` - Stop typing indicator

### Incoming (Server → Client)
- `previous_messages_{conversationId}` - Historical messages after joining
- `receive_message_{conversationId}` - New message (including own message acknowledgment)
- `message_delivered_{conversationId}` - Message delivery confirmation
- `messages_read_{conversationId}` - Read receipt
- `typing_{conversationId}` - Other user typing
- `stop_typing_{conversationId}` - Other user stopped typing
- `conversation_updated` - Conversation metadata changed
- `presence_update_{conversationId}` - User online/offline status

---

## Message States

1. **sending** - Message created locally, not yet sent to server
2. **sent** - Server acknowledged receipt (own message came back)
3. **delivered** - Message delivered to recipient's device
4. **read** - Recipient has read the message
5. **failed** - Failed to send (timeout or error)

---

## Persistence Strategy

### What Gets Saved to Local DB?

#### ✅ Always Saved
- All sent messages (immediately, optimistically)
- All received messages (from socket events)
- Own messages with server IDs (when acknowledged)
- Message delivery states (sent, delivered, read)
- Conversation metadata (last message, unread count)
- Other participant details

#### ❌ Never Saved
- Typing indicators (transient)
- Presence status (cached in memory, refreshed on reconnect)

---

## Synchronization Points

### 1. App Start
- Load from local DB → Display UI
- Connect socket → Sync missed messages

### 2. Message Sent
- Save locally → Update UI
- Send via socket → Update with server ID

### 3. Message Received
- Socket event → Save to DB → Update UI

### 4. App Backgrounded
- Socket stays connected
- Messages continue to arrive and save to DB

### 5. App Killed & Restarted
- All messages persist in local DB
- UI shows all messages immediately
- Socket reconnects and syncs any missed messages

---

## Why Messages Disappear (Root Cause)

### ❌ Old Implementation (chat_detail_screen.dart)
```dart
final List<ChatMessage> _messages = []; // Local state only!

// Messages were never saved to DB
// On app restart, _messages is empty
```

### ✅ New Implementation (chat_detail_screen_enhanced.dart)
```dart
final chatState = ref.watch(chatProvider(widget.conversationId));
final messages = chatState.messages; // From provider → DB

// Provider loads from DB on init
// Messages persist across app restarts
```

---

## Testing Checklist

### ✅ Message Persistence
- [ ] Send message → Close app → Reopen → Message still there
- [ ] Receive message → Close app → Reopen → Message still there
- [ ] Send 10 messages → Close app → Reopen → All 10 messages there

### ✅ Real-time Updates
- [ ] User A sends message → User B sees it immediately
- [ ] User B sends message → User A sees it immediately
- [ ] Both users stay in chat → Messages sync in real-time

### ✅ Offline Mode
- [ ] Turn off internet → Send message → Shows "sending"
- [ ] Turn on internet → Message changes to "sent"
- [ ] Receive messages while offline → Show when back online

### ✅ Conversation List
- [ ] Send message → Conversation moves to top of list
- [ ] Receive message → Conversation moves to top with unread badge
- [ ] Open conversation → Unread count resets

---

## Key Files

### State Management
- `lib/features/chat/providers/chat_provider.dart` - Chat state & logic
- `lib/features/chat/providers/conversations_provider.dart` - Conversation list state
- `lib/features/chat/providers/chat_state.dart` - State models

### Data Layer
- `lib/features/chat/repository/chat_repository.dart` - Data orchestration
- `lib/features/chat/data_source/chat_local_data_source.dart` - SQLite operations
- `lib/features/chat/data_source/chat_remote_data_source.dart` - API calls

### Socket Layer
- `lib/features/chat/services/chat_socket_service.dart` - Socket.IO client

### UI Layer
- `lib/features/chat/view/chat_detail_screen_enhanced.dart` - Chat screen (CORRECT)
- `lib/features/chat/view/chat_tab.dart` - Conversation list
- `lib/features/chat/widget/chat_tile.dart` - Conversation list item

---

## Common Issues & Solutions

### Issue: Messages disappear on app restart
**Cause**: UI using local state instead of provider
**Solution**: Use `ChatDetailScreenEnhanced` which watches `chatProvider`

### Issue: Duplicate messages after app restart
**Cause**: Client message (with client ID) and server message (with server ID) both saved to DB
**Solution**: Delete client message before saving server message:
```dart
// When receiving own message back from server
final clientMessageId = matchedMessage.id;
if (clientMessageId != message.id) {
  _repository.deleteMessageLocally(clientMessageId); // Delete client version
}
_repository.saveMessageLocally(serverMessage); // Save server version
```

### Issue: Message acknowledgment timeout
**Cause**: Not joined to conversation room before sending
**Solution**: Ensure `joinConversation` is called before `sendMessage`

### Issue: Conversation list not updating
**Cause**: Not listening to `conversation_updated` socket event
**Solution**: `ConversationsNotifier` listens and updates on event

### Issue: Unread count not resetting
**Cause**: Not calling `markMessagesAsRead` when viewing chat
**Solution**: Auto-call in `_handleNewMessage` if recipient is current user

### Issue: Message order gets mashed/scrambled on app restart
**Cause**: Messages added to state without sorting, but loaded from DB with sorting
**Solution**: Always sort messages by timestamp after adding to state:
```dart
final updatedMessages = [...state.messages, newMessage];
updatedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
state = state.copyWith(messages: updatedMessages);
```

### Issue: Message order incorrect across different timezones
**Cause**: Timestamps stored in local timezone instead of UTC
**Solution**: Always use UTC for all timestamps:
```dart
// Creating timestamps
timestamp: DateTime.now().toUtc()

// Parsing timestamps
timestamp: DateTime.parse(json['timestamp']).toUtc()

// Display to user (only time to use local)
Text(DateFormat('hh:mm a').format(message.timestamp.toLocal()))
```
See `TIMEZONE_HANDLING.md` for complete details.

---

## Summary

**The golden rule**: UI always reads from local DB. Socket and API work in the background to keep the DB synchronized.

This ensures:
- ✅ Instant UI updates (no loading spinners)
- ✅ Offline support (works without internet)
- ✅ Data persistence (survives app restarts)
- ✅ Real-time sync (socket updates in background)
- ✅ Consistency (single source of truth: local DB)

