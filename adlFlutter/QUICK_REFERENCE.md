# 🚀 Quick Reference - Sequence-Based Pagination

## Backend API

### Single Endpoint
```
GET /api/conversationschat/:conversationId
```

### Parameters
| Parameter | Type | Description |
|-----------|------|-------------|
| `before_sequence` | int | Load messages BEFORE this sequence |
| `after_sequence` | int | Load messages AFTER this sequence |
| `limit` | int | Messages per page (default: 50) |

### Three Use Cases
```bash
# 1. Initial Load
GET /api/conversationschat/conv_12_21?limit=50

# 2. Load History (scroll up)
GET /api/conversationschat/conv_12_21?before_sequence=100&limit=50

# 3. Sync New (background)
GET /api/conversationschat/conv_12_21?after_sequence=200&limit=100
```

---

## Flutter Usage

### Load Initial Messages
```dart
final messagePage = await repository.getMessages(conversationId);
```

### Load More History
```dart
final oldestSeq = messages.first.sequenceNumber;
final messagePage = await repository.getMessages(
  conversationId,
  beforeSequence: oldestSeq,
  limit: 50,
);
```

### Sync New Messages
```dart
final newestSeq = messages.last.sequenceNumber;
final messagePage = await repository.getMessages(
  conversationId,
  afterSequence: newestSeq,
  limit: 100,
);

if (messagePage.hasGap) {
  print('Gap detected: ${messagePage.gapInfo.missingCount} messages');
}
```

---

## Response Structure

```json
{
  "success": true,
  "conversations": [...],  // Array of messages
  "pagination": {
    "oldestSequence": 1,
    "newestSequence": 50,
    "hasMore": true,
    "count": 50
  },
  "hasGap": false,  // true if messages are missing
  "gapInfo": {      // only if hasGap is true
    "lastKnownSequence": 200,
    "currentMaxSequence": 500,
    "missingCount": 300
  }
}
```

---

## Database Setup

```sql
-- Run once
mysql -u user -p database < backend_migration_sequence.sql
```

---

## Key Files Changed

### Backend
- `backend_migration_sequence.sql` ✅
- `controllers/API/chatHistoryController.js` ✅
- `controllers/API/chatHistoryRoutes.js` ✅

### Frontend
- `lib/features/chat/models/chat_message.dart` ✅
- `lib/features/chat/data_source/chat_remote_data_source.dart` ✅
- `lib/features/chat/repository/chat_repository.dart` ✅
- `lib/features/chat/providers/chat_provider.dart` ✅

---

## Quick Test

```bash
# Test backend
curl "http://localhost:3000/api/conversationschat/conv_12_21?limit=5"

# Should return:
# - success: true
# - conversations: array of 5 messages
# - pagination: object with oldestSequence, newestSequence, hasMore
```

---

## Common Patterns

### Check for New Messages
```dart
if (messagePage.pagination.hasMore) {
  // More messages available
}
```

### Handle Gap
```dart
if (messagePage.hasGap) {
  // Automatically handled by _fillMessageGap()
  // Check logs for details
}
```

### Sort Messages
```dart
messages.sort((a, b) {
  if (a.sequenceNumber != null && b.sequenceNumber != null) {
    return a.sequenceNumber!.compareTo(b.sequenceNumber!);
  }
  return a.timestamp.compareTo(b.timestamp);
});
```

---

## Debug Logging

```dart
// Enable in ChatProvider
_logger.i('Loaded ${messagePage.messages.length} messages');
_logger.i('Oldest seq: ${messagePage.oldestSequence}');
_logger.i('Newest seq: ${messagePage.newestSequence}');
_logger.i('Has more: ${messagePage.hasMoreMessages}');

if (messagePage.hasGap) {
  _logger.w('Gap: ${messagePage.gapInfo.missingCount} messages missing');
}
```

---

## That's It!

**Three use cases, one API, production-ready pagination.** 🎯

See full documentation:
- `CHAT_HISTORY_API_GUIDE.md` - Detailed API guide
- `FRONTEND_INTEGRATION_SUMMARY.md` - Flutter integration  
- `IMPLEMENTATION_COMPLETE.md` - Complete overview

