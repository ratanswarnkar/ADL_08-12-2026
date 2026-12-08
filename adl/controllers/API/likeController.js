import { toggleLikeService } from "../../models/likeModel.js";
import { getSinglePostService} from "../../models/postModel.js";
import { getUserById } from "../../models/usersModel.js";
import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";

export const toggleLikeController = async (req, res) => {
  try {
    const { post_id, user_id } = req.body;

    const result = await toggleLikeService(post_id, user_id);
    const fullPost = await getSinglePostService(post_id, user_id);
    const post_user_id=fullPost.user_id;
      
       const userData=await getUserById(user_id);
        const fullname=userData.username;
        const followData=await getUserById(post_user_id);
        const fcm_tokens=followData.fcm_token;
        const template_key='post_like';
        const template = await NotificationTemplateModel.getByTemplateKey(template_key);
        const { titles, descriptions } = parseNotificationTemplate(template, {
              username:fullname
            });
            const template_title = titles;
            const template_description = descriptions;
            await sendPushNotification({
                    token: fcm_tokens,
                    title: template_title,
                    body: template_description,
                    data: {
                      type: "postlike",
                      follower_id:"postlike"
                    }
                  });
      
      
        req.io.emit("home:new_post", {
              post: fullPost
            });
        req.io.emit("home:postIdwise", {
          post: fullPost
        });
        res.json({
          status: true,
          liked: result.liked,
          message: result.liked ? "Post liked" : "Like removed"
        });

  } catch (err) {
    res.status(500).json({ status: false, message: err.message });
  }
};
