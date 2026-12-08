import db from "../config/db.js";
import { boolToInt,intToBool  } from "../helpers/boolToInt.js";

export const updateUserSettings = async (user_id, body) => {
  const allowedFields = [
    "match_switch",
    "prevent_following_room",
    "who_can_chat_to_me",
    "mysterious_visitor",
    "push_notification",
    "in_app_notification",
    "content_language"
  ];

  // 1. Check if record exists
  const [existing] = await db.query(
    "SELECT id FROM user_settings WHERE user_id = ?",
    [user_id]
  );

  // Build fields for update/insert
  const fields = [];
  const values = [];

  for (const key of allowedFields) {
    if (body[key] !== undefined) {
      fields.push(key);
      values.push(boolToInt(body[key])); // ⚡ Convert TRUE/FALSE → 1/0
    }
  }

  if (!fields.length) {
    throw new Error("No valid fields provided for update");
  }

  // 2. Record exists → UPDATE
  if (existing.length > 0) {
    const updateSql = `
      UPDATE user_settings
      SET ${fields.map((f) => `${f} = ?`).join(", ")},
          updated_at = NOW()
      WHERE user_id = ?
    `;

    values.push(user_id);

    const [result] = await db.query(updateSql, values);
    return { action: "updated", result };
  }

  // 3. No record → INSERT
  const insertFields = [...fields, "user_id"];
  const placeholders = insertFields.map(() => "?");
  const insertValues = [...values, user_id];

  const insertSql = `
    INSERT INTO user_settings (${insertFields.join(", ")})
    VALUES (${placeholders.join(", ")})
  `;

  const [insertResult] = await db.query(insertSql, insertValues);
  return { action: "inserted", result: insertResult };
};

export const getUserSettingsService = async (user_id) => {
  const [rows] = await db.query(
    `SELECT 
        id,
        user_id,
        match_switch,
        prevent_following_room,
        who_can_chat_to_me,
        mysterious_visitor,
        push_notification,
        in_app_notification,
        content_language,
        created_at,
        updated_at
     FROM user_settings
     WHERE user_id = ?`,
    [user_id]
  );

  if (rows.length === 0) return null;

  const data = rows[0];

  // Convert back to boolean
  data.match_switch = intToBool(data.match_switch);
  data.prevent_following_room = intToBool(data.prevent_following_room);
  data.mysterious_visitor = intToBool(data.mysterious_visitor);
  data.in_app_notification = intToBool(data.in_app_notification);

  // Text fields remain same
  return data;
};