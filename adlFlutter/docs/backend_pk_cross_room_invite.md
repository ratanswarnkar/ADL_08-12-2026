# Backend fix (required): `invite_join_pk` + `pk_join_invite`

## Flutter / voice-party order (same for live)

1. **Create PK** — `pk:request_live` (live) or `pk:request_1v1` (voice party) → ack includes `pk_uid`
2. **Invite** — live cross-room: `invite_join_pk` with `pk_uid`; same-room: server broadcasts `pk:invite` with `pk_uid`
3. **Accept / reject** — live: `pk:accept_live` / `pk:reject_live`; voice party: `pk:accept` / `pk:reject` (with `{ pk_uid }`)

Voice party `pk:invite` is **not** handled when payload has `live_id` (see `room_socket_provider` — live uses `LivePkNotifier`).

## Cross-room flow

```javascript
// 1) Inviter app already called pk:request_live and got pk_uid
// 2) Inviter app emits
socket.emit("invite_join_pk", { liveId, invitedUserId, inviterId, userA, userB, pk_uid, duration_seconds });

// 3) Server → opponent socket room (must forward pk_uid)
io.to(invitedUserId).emit("pk_join_invite", {
  liveId,
  invitedUserId,
  inviterId,   // required for accept without extra round-trip
  userA: inviterId,
  userB: invitedUserId,
  pk_uid,      // required for pk:accept / pk:reject
  message: "You have received a PK join invitation",
});
```

## Problem in your current handler

```javascript
const users = liveUsers.get(liveId);
const invitedUser = users[invitedUserId];
if (!invitedUser) {
  return socket.emit("error", "Invited user not found");
}
```

User **199** is in **live 55**, you invite from **live 56** → `users[199]` is **undefined** → invite **never sent** → opponent app shows only `get_live_users`, no `pk_join_invite`.

Cross-room PK mein **`liveUsers` check hatao**.

## Replace with this

```javascript
// On connect — zaroori for io.to(userId) (HTML test page uses register_user)
socket.on("register_user", (userId) => {
  const id = String(userId ?? "").trim();
  if (id) socket.join(id);
});

socket.on("join", (userId) => {
  const id = String(userId ?? "").trim();
  if (id) socket.join(id);
});

socket.on("identify", (userId) => {
  const id = String(userId ?? "").trim();
  if (id) socket.join(id);
});

socket.on("invite_join_pk", async ({ liveId, invitedUserId }) => {
  try {
    const lid = String(liveId ?? "").trim();
    const target = String(invitedUserId ?? "").trim();

    if (!lid || !target) {
      return socket.emit("error", "liveId and invitedUserId required");
    }

    // Optional: inviter socket id for logging
    const inviterId = String(socket.userId ?? "").trim();

    const pk_uid = "<create via PKController / pk:request_live>";

    io.to(target).emit("pk_join_invite", {
      liveId: lid,
      inviterId,
      invitedUserId: target,
      userA: inviterId,
      userB: target,
      pk_uid,
      message: "You have received a PK join invitation",
    });

    io.to(`live_${lid}`).emit("pk_invite_sent", { invitedUserId: target });
  } catch (err) {
    socket.emit("error", err.message);
  }
});
```

## Accept / reject

**Live PK (Flutter):** `pk:accept_live` / `pk:reject_live` with `{ pk_uid }`.

**Voice party / room PK (unchanged):** `pk:accept` / `pk:reject` with `{ pk_uid }`.

```javascript
// Live
socket.on("pk:accept_live", async (data, cb) => { /* … */ cb?.({ status: true, data: result }); });
socket.on("pk:reject_live", async (data, cb) => { /* … */ cb?.({ status: true, data: result }); });

// Voice party
socket.on("pk:accept", async (data, cb) => { /* … */ });
socket.on("pk:reject", async (data, cb) => { /* … */ });
```

Flutter still listens to broadcast `pk:accept`, `pk:accept_live`, and `pk:accepted` for live UI updates.

## Also broadcast `pk:invite` to both users

After `pk:request_live` creates `pk_uid`, emit `pk:invite` to **both** user rooms (not only `live_${liveId}`):

```javascript
io.to(String(userA)).emit("pk:invite", payload);
io.to(String(userB)).emit("pk:invite", payload);
```

Flutter ab `pk:invite` accept karta hai jab `userA` / `userB` match ho — chahe `live_id` alag ho (cross-room).

## `pk:wait_tick`

Emit to both participants by `pk_uid` (both apps filter by `pk_uid`):

```javascript
io.to(String(userA)).emit("pk:wait_tick", { pk_uid, seconds_left });
io.to(String(userB)).emit("pk:wait_tick", { pk_uid, seconds_left });
```
