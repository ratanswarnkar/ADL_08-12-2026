# Config API - Payment Type Backend Fix

## Error
```
"getPaymentType is not defined"
```

The config API (`GET /api/config`) fails with 500 because the backend calls `getPaymentType()` but it's not defined.

## Backend Fix Required

Add the `getPaymentType` function and include it in the config response.

### 1. Add getPaymentType function (Node.js/Express example)

```javascript
// Example: Fetch payment types from database
async function getPaymentType() {
  try {
    const paymentTypes = await db.query(
      'SELECT id, name, code, description, status, created_at, updated_at FROM payment_types WHERE status = 1 ORDER BY id'
    );
    return paymentTypes.rows || paymentTypes;
  } catch (err) {
    console.error('getPaymentType error:', err);
    return [];
  }
}
```

### 2. Include in config endpoint response

In your config API handler, add `paymentType` to the response:

```javascript
// In your config route handler
const config = {
  success: true,
  interests: await getInterests(),
  // ... other config fields ...
  paymentType: await getPaymentType(),  // Add this
};
res.json(config);
```

### 3. Expected Response Format

The `paymentType` field should be an **array of objects**:

```json
{
  "success": true,
  "interests": [...],
  "paymentType": [
    {
      "id": 1,
      "name": "Cash",
      "code": "CASH",
      "description": "Physical cash payment",
      "status": 1,
      "created_at": "2026-02-26T05:32:17.000Z",
      "updated_at": "2026-02-26T05:32:17.000Z"
    },
    {
      "id": 10,
      "name": "USDT",
      "code": "USDT",
      "description": "Tether crypto payment",
      "status": 1,
      "created_at": "2026-02-26T05:32:17.000Z",
      "updated_at": "2026-02-26T05:32:17.000Z"
    }
  ]
}
```

### 4. Database Table (if not exists)

```sql
CREATE TABLE payment_types (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  code VARCHAR(50) NOT NULL,
  description TEXT,
  status INT DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### 5. Temporary Workaround (if backend fix takes time)

Until `getPaymentType` is added, you can return an empty array to avoid the 500 error:

```javascript
paymentType: []  // Or wrap getPaymentType in try-catch and return [] on error
```
