# Chat History API - Single Unified Endpoint Documentation

## Overview

Instead of multiple endpoints, we have **ONE API** that handles all message pagination cases based on simple query parameters.

## 🎯 Single Endpoint

```
GET /api/conversationschat/:conversationId
```

## 📋 Query Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `before_sequence` | number | No | Load messages BEFORE this sequence (history) |
| `after_sequence` | number | No | Load messages AFTER this sequence (sync) |
| `limit` | number | No | Number of messages (default: 50, max: 1000) |

**Note:** Cannot use `before_sequence` and `after_sequence` together.

---

## 🔄 Three Use Cases (One API)

### 1. **Initial Load** (No parameters)
First time opening chat - Get latest messages

```bash
GET /api/conversationschat/conv_12_21?limit=50
```

**Response:**
```json
{
  "success": true,
  "conversations": [
    {
      "id": "msg_1450",
      "conversation_id": "conv_12_21",
      "sender_id": 12,
      "recipient_id": 21,
      "content": "Hello!",
      "timestamp": "2024-01-15T10:30:00Z",
      "sequence_number": 1450,
      "...": "..."
    }
    // ... 49 more messages
  ],
  "pagination": {
    "oldestSequence": 1,
    "newestSequence": 50,
    "hasMore": true,
    "count": 50
  },
  "hasGap": false
}
```

---

### 2. **Load History** (Scroll up / Pagination)
User scrolls up - Get older messages

```bash
GET /api/conversationschat/conv_12_21?before_sequence=100&limit=50
```

**What it does:**
- Returns 50 messages BEFORE sequence 100
- i.e., messages with sequence 50-99

**Response:**
```json
{
  "success": true,
  "conversations": [ /* 50 older messages */ ],
  "pagination": {
    "oldestSequence": 50,
    "newestSequence": 99,
    "hasMore": true,  // More history available
    "count": 50
  }
}
```

---

### 3. **Sync New Messages** (Background refresh)
Get messages received while app was in background

```bash
GET /api/conversationschat/conv_12_21?after_sequence=200&limit=100
```

**What it does:**
- Returns ALL messages AFTER sequence 200
- Automatically detects gaps (if user was offline)

**Response (Normal case):**
```json
{
  "success": true,
  "conversations": [ /* 5 new messages */ ],
  "pagination": {
    "oldestSequence": 201,
    "newestSequence": 205,
    "hasMore": false,  // No more new messages
    "count": 5
  },
  "hasGap": false,
  "gapInfo": null
}
```

**Response (Gap detected - user was offline):**
```json
{
  "success": true,
  "conversations": [ /* 100 messages */ ],
  "pagination": {
    "oldestSequence": 201,
    "newestSequence": 300,
    "hasMore": true,  // More messages available
    "count": 100
  },
  "hasGap": true,
  "gapInfo": {
    "lastKnownSequence": 200,
    "currentMaxSequence": 500,
    "missingCount": 300,
    "receivedCount": 100,
    "totalMessages": 500
  }
}
```

---

## 💡 How It Works Internally

The **same function** handles all cases with simple conditions:

```javascript
// Controller logic (simplified)
if (afterSequence) {
  // Case 1: Load NEWER messages
  sql = "SELECT * WHERE sequence_number > ? ORDER BY sequence_number ASC";
  
} else if (beforeSequence) {
  // Case 2: Load OLDER messages
  sql = "SELECT * WHERE sequence_number < ? ORDER BY sequence_number DESC";
  
} else {
  // Case 3: INITIAL load
  sql = "SELECT * ORDER BY sequence_number DESC LIMIT ?";
}
```

---

## 🚀 Client-Side Usage Examples

### Flutter Example

```dart
class ChatRepository {
  // Initial load
  Future<List<ChatMessage>> getInitialMessages(String convId) async {
    final response = await apiClient.get(
      'conversationschat/$convId',
      queryParameters: {'limit': 50},
    );
    return parseMessages(response.data['conversations']);
  }
  
  // Load older messages (pagination)
  Future<List<ChatMessage>> loadMoreHistory(
    String convId,
    int oldestSequence,
  ) async {
    final response = await apiClient.get(
      'conversationschat/$convId',
      queryParameters: {
        'before_sequence': oldestSequence,
        'limit': 50,
      },
    );
    return parseMessages(response.data['conversations']);
  }
  
  // Sync new messages
  Future<List<ChatMessage>> syncNewMessages(
    String convId,
    int newestSequence,
  ) async {
    final response = await apiClient.get(
      'conversationschat/$convId',
      queryParameters: {
        'after_sequence': newestSequence,
        'limit': 100,
      },
    );
    
    // Check for gaps
    if (response.data['hasGap'] == true) {
      print('Gap detected! Missing ${response.data['gapInfo']['missingCount']} messages');
      // Keep calling with hasMore until all messages synced
    }
    
    return parseMessages(response.data['conversations']);
  }
}
```

### JavaScript/React Example

```javascript
// Initial load
const loadInitialMessages = async (conversationId) => {
  const response = await fetch(
    `/api/conversationschat/${conversationId}?limit=50`
  );
  const data = await response.json();
  return data.conversations;
};

// Load more history
const loadMoreHistory = async (conversationId, oldestSeq) => {
  const response = await fetch(
    `/api/conversationschat/${conversationId}?before_sequence=${oldestSeq}&limit=50`
  );
  const data = await response.json();
  return data.conversations;
};

// Sync new messages
const syncNewMessages = async (conversationId, newestSeq) => {
  const response = await fetch(
    `/api/conversationschat/${conversationId}?after_sequence=${newestSeq}&limit=100`
  );
  const data = await response.json();
  
  if (data.hasGap) {
    console.log(`Gap detected: ${data.gapInfo.missingCount} messages missing`);
  }
  
  return data.conversations;
};
```

---

## 📊 Complete Flow Diagram

```
User Opens Chat
      ↓
GET /conversationschat/conv_12_21?limit=50
      ↓
[Seq 1-50] displayed
      ↓
User Scrolls Up
      ↓
GET /conversationschat/conv_12_21?before_sequence=1&limit=50
      ↓
[History loaded]
      ↓
New Messages Arrive (Socket)
      ↓
Client tracks: newestSequence = 50
      ↓
Background Sync Timer (every 30s)
      ↓
GET /conversationschat/conv_12_21?after_sequence=50&limit=100
      ↓
[New messages 51-55 loaded]
      ↓
User was Offline (Gap detected)
      ↓
GET /conversationschat/conv_12_21?after_sequence=50&limit=100
      ↓
hasGap: true, missingCount: 200
      ↓
Keep calling until hasGap: false
```

---

## ✅ Advantages of Single API Approach

1. **Simple** - One endpoint to remember
2. **Clean** - No confusion about which endpoint to use
3. **Efficient** - Same code path, optimized queries
4. **Flexible** - Easy to add features without new endpoints
5. **Maintainable** - Single function to debug and improve

---

## 🔧 Integration Steps

### 1. Import and Mount Routes (Express)

```javascript
// server.js or app.js
import chatHistoryRoutes from './controllers/API/chatHistoryRoutes.js';

app.use('/api', chatHistoryRoutes);
```

### 2. Test the API

```bash
# Initial load
curl "http://localhost:3000/api/conversationschat/conv_12_21?limit=50"

# Load history
curl "http://localhost:3000/api/conversationschat/conv_12_21?before_sequence=100&limit=50"

# Sync new
curl "http://localhost:3000/api/conversationschat/conv_12_21?after_sequence=200&limit=100"
```

---

## 🎯 Summary

**One API, Three Use Cases:**
- No `before_sequence` or `after_sequence` = **Initial Load**
- With `before_sequence` = **Load History**
- With `after_sequence` = **Sync New** (+ Gap Detection)

Simple, reliable, production-ready! 🚀

