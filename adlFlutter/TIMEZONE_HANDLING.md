# Timezone Handling in Chat System

## Overview
The server returns timestamps in **UTC timezone**. To ensure consistent message ordering and display across different timezones, the app now handles all timestamps in UTC internally and converts to local time only for display.

---

## Strategy: UTC Everywhere

### Core Principle
**Store and compare in UTC, display in local time**

- ✅ All timestamps stored in UTC
- ✅ All timestamp comparisons done in UTC
- ✅ Convert to local time only when displaying to user

---

## Changes Made

### 1. ChatMessage Model (`lib/features/chat/models/chat_message.dart`)

#### Parsing from JSON (Server → App)
```dart
// Before
timestamp: DateTime.parse(json['timestamp'] as String)

// After
timestamp: DateTime.parse(json['timestamp'] as String).toUtc()
```

**Applied to:**
- `timestamp` (message creation time)
- `created_at` (fallback field)
- `delivered_at` (delivery confirmation time)
- `read_at` (read receipt time)

### 2. Conversation Model (`lib/features/chat/models/conversation.dart`)

#### Parsing from JSON
```dart
// Before
createdAt: DateTime.parse(json['created_at'] as String)
updatedAt: DateTime.parse(json['updated_at'] as String)

// After
createdAt: DateTime.parse(json['created_at'] as String).toUtc()
updatedAt: DateTime.parse(json['updated_at'] as String).toUtc()
```

**Applied to:**
- `createdAt` (conversation creation time)
- `updatedAt` (last update time)
- `lastMessageAt` (last message timestamp)

### 3. Local Database (`lib/features/chat/data_source/chat_local_data_source.dart`)

#### Loading from SQLite
```dart
// Before
timestamp: DateTime.parse(map['timestamp'] as String)

// After
timestamp: DateTime.parse(map['timestamp'] as String).toUtc()
```

**Why?** Ensures timestamps loaded from local DB are also in UTC, maintaining consistency.

### 4. ChatProvider (`lib/features/chat/providers/chat_provider.dart`)

#### Creating New Messages
```dart
// Before
timestamp: DateTime.now()

// After
timestamp: DateTime.now().toUtc()
```

#### Updating Read Status
```dart
// Before
readAt: DateTime.now()

// After
readAt: DateTime.now().toUtc()
```

---

## Why UTC?

### Problem Without UTC
```
User A (New York, UTC-5):
  Sends message at 10:00 AM local → Stored as 10:00
  
User B (London, UTC+0):
  Receives message → Sees 10:00
  Sends reply at 10:30 AM local → Stored as 10:30
  
User A sees:
  Their message: 10:00 (actually 10:00 AM EST = 3:00 PM UTC)
  Reply: 10:30 (actually 10:30 AM GMT = 10:30 AM UTC)
  
❌ Reply appears BEFORE original message! (10:30 < 15:00)
```

### Solution With UTC
```
User A (New York, UTC-5):
  Sends message at 10:00 AM local → Stored as 15:00 UTC ✅
  
User B (London, UTC+0):
  Receives message → Stored as 15:00 UTC ✅
  Sends reply at 10:30 AM local → Stored as 10:30 UTC ✅
  
Correct order: 10:30 UTC < 15:00 UTC ✅
```

---

## Display to User

### Formatting for Display
When showing timestamps to users, convert from UTC to local time:

```dart
// In UI widgets
Text(
  DateFormat('hh:mm a').format(message.timestamp.toLocal()),
)

// Example:
// Stored: 2025-12-12 15:00:00 UTC
// User in NYC sees: 10:00 AM
// User in London sees: 3:00 PM
```

### Common Date Formats
```dart
// Time only (for today's messages)
DateFormat('hh:mm a').format(timestamp.toLocal())
// Output: "10:30 AM"

// Date and time
DateFormat('MMM dd, hh:mm a').format(timestamp.toLocal())
// Output: "Dec 12, 10:30 AM"

// Relative time (for recent messages)
final now = DateTime.now();
final difference = now.difference(timestamp.toLocal());
if (difference.inMinutes < 60) {
  return '${difference.inMinutes}m ago';
} else if (difference.inHours < 24) {
  return '${difference.inHours}h ago';
}
```

---

## Message Ordering

### Sorting by Timestamp
```dart
messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
```

**Why it works now:**
- All timestamps are in UTC
- Comparison is consistent regardless of user's timezone
- Messages always appear in chronological order

### Example
```dart
// Messages from different timezones
Message 1: 2025-12-12 10:00:00 UTC (User in NYC sent at 5:00 AM local)
Message 2: 2025-12-12 10:30:00 UTC (User in London sent at 10:30 AM local)
Message 3: 2025-12-12 11:00:00 UTC (User in Tokyo sent at 8:00 PM local)

// Sorted correctly: [Message 1, Message 2, Message 3]
```

---

## Database Storage

### SQLite Storage Format
Timestamps are stored as ISO 8601 strings in UTC:

```sql
INSERT INTO messages (id, timestamp, ...) 
VALUES ('msg1', '2025-12-12T15:00:00.000Z', ...);
```

### Query Results
When loading from DB:
```dart
final timestamp = DateTime.parse(map['timestamp'] as String).toUtc();
// Ensures loaded timestamps are also in UTC
```

---

## Server Communication

### Sending to Server
```dart
message.toJson() // timestamp is already UTC
// Server receives: "2025-12-12T15:00:00.000Z"
```

### Receiving from Server
```dart
ChatMessage.fromJson(json) // Parses and converts to UTC
// Server sends: "2025-12-12T15:00:00.000Z"
// App stores: DateTime(2025, 12, 12, 15, 0, 0, isUtc: true)
```

---

## Testing Timezone Handling

### Test Cases

#### 1. Same Timezone
```
User A (UTC+0) sends at 10:00 AM
User B (UTC+0) receives at 10:00 AM
✅ Both see message at 10:00 AM
```

#### 2. Different Timezones
```
User A (UTC-5) sends at 10:00 AM (15:00 UTC)
User B (UTC+0) receives at 3:00 PM (15:00 UTC)
✅ Both see correct local time
✅ Stored as 15:00 UTC
```

#### 3. Message Ordering
```
User A (UTC-5) sends at 10:00 AM → 15:00 UTC
User B (UTC+0) sends at 11:00 AM → 11:00 UTC
✅ User B's message appears BEFORE User A's (11:00 < 15:00)
```

#### 4. Daylight Saving Time
```
User sends message before DST change
User receives message after DST change
✅ Timestamp remains consistent (stored in UTC)
```

#### 5. App Restart
```
Send messages in one timezone
Travel to different timezone
Restart app
✅ Messages load in correct order
✅ Displayed in new local time
```

---

## Best Practices

### ✅ DO
- Always use `.toUtc()` when creating timestamps
- Always use `.toUtc()` when parsing timestamps from JSON/DB
- Use `.toLocal()` only when displaying to user
- Sort messages by UTC timestamp
- Store timestamps in ISO 8601 format with 'Z' suffix

### ❌ DON'T
- Don't use `DateTime.now()` without `.toUtc()`
- Don't compare timestamps without ensuring both are UTC
- Don't store timestamps in local timezone
- Don't format timestamps for storage (use ISO 8601)
- Don't assume server timestamps are in local time

---

## Migration Notes

### Existing Data
If you have existing messages with local timestamps:

```dart
// One-time migration script
Future<void> migrateTimestampsToUtc() async {
  final db = await database;
  final messages = await db.query('messages');
  
  for (final msg in messages) {
    final localTime = DateTime.parse(msg['timestamp'] as String);
    final utcTime = localTime.toUtc();
    
    await db.update(
      'messages',
      {'timestamp': utcTime.toIso8601String()},
      where: 'id = ?',
      whereArgs: [msg['id']],
    );
  }
}
```

---

## Summary

### What Changed
1. All `DateTime.parse()` calls now use `.toUtc()`
2. All `DateTime.now()` calls now use `.toUtc()`
3. Database loads timestamps as UTC
4. JSON parsing converts to UTC

### What Stayed the Same
- Database storage format (ISO 8601 strings)
- Server API contract (sends/receives UTC)
- UI display logic (converts to local for display)

### Result
- ✅ Consistent message ordering across all timezones
- ✅ Correct timestamp display for each user's timezone
- ✅ No more "message order scrambled" issues
- ✅ Works correctly during DST changes
- ✅ Works correctly when traveling across timezones

---

## Files Modified

1. `lib/features/chat/models/chat_message.dart` - Added `.toUtc()` to timestamp parsing
2. `lib/features/chat/models/conversation.dart` - Added `.toUtc()` to date parsing
3. `lib/features/chat/data_source/chat_local_data_source.dart` - Added `.toUtc()` to DB reads
4. `lib/features/chat/providers/chat_provider.dart` - Added `.toUtc()` to timestamp creation

---

## References

- [Dart DateTime Documentation](https://api.dart.dev/stable/dart-core/DateTime-class.html)
- [ISO 8601 Standard](https://en.wikipedia.org/wiki/ISO_8601)
- [Working with Timezones in Flutter](https://flutter.dev/docs/cookbook/networking/background-parsing#4-move-this-work-to-a-separate-isolate)

