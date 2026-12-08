import { sendPushNotification,sendTopicNotification } from "../helpers/notification.helper.js";

export const newMessageNotify = async (req, res) => {
  await sendPushNotification({
    token: req.body.fcm_token,
    title: "New Message",
    body: "You received a new message",
    data: {
      type: "chat",
      room_id: "12"
    }
  });
  res.json({ success: true });
};

export const newTopicMessageNotify = async (req, res) => {
  await sendTopicNotification({
      topic: "follower_4",
      title: "🎧 Live Room Update",
      body: "Host changed the music",
      data: {
        type: "room",
        room_id: "12",
        event: "music_change"
      }
    });
  res.json({ success: true });
};
