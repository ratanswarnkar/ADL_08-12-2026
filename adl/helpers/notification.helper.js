import admin from "../config/firebase.js";

/**
 * Send notification to single device
 */
export const sendPushNotification = async ({
  token,
  title,
  body,
  data = {}
}) => {
  try {
      return;
    const message = {
      token,
      notification: { title, body },
      data
    };

    return await admin.messaging().send(message);
  } catch (error) {
    console.error("❌ Push Error:", error.message);
    throw error;
  }
};

/**
 * Send notification to multiple devices
 */
export const sendBulkNotification = async ({
  tokens,
  title,
  body,
  data = {}
}) => {
  try {
    const message = {
      tokens,
      notification: { title, body },
      data
    };

    return await admin.messaging().sendMulticast(message);
  } catch (error) {
    console.error("❌ Bulk Push Error:", error.message);
    throw error;
  }
};

/**
 * Send notification using Topic (rooms, live users)
 */
export const sendTopicNotification = async ({
  topic,
  title,
  body,
  data = {}}) => {
  const message = {
    topic,
    notification: {
      title,
      body
    },
    data
  };

  return await admin.messaging().send(message);
};
