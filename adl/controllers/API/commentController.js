import commentModel from "../../models/commentModel.js";
import { getSinglePostService} from "../../models/postModel.js";
import { getUserById } from "../../models/usersModel.js";
import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";

import db from "../../config/db.js";

export default {

  // ADD COMMENT OR SUBCOMMENT
 addComment: async (req, res) => {
  try {
    const { user_id, post_id, comment, parent_id, tagged_user_id } = req.body;

    await commentModel.addComment({
      user_id,
      post_id,
      comment,
      parent_id,
      tagged_user_id: tagged_user_id || null
    });
      const fullPost = await getSinglePostService(post_id);
      const post_user_id=fullPost.user_id;
      
       const userData=await getUserById(user_id);
        const fullname=userData.username;
        const followData=await getUserById(post_user_id);
        const fcm_tokens=followData.fcm_token;
        const template_key='post_comment';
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
                      type: "postComment",
                      follower_id:"postComment"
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
      msg: "Comment added successfully"
    });

  } catch (err) {
    res.status(500).json({ status: false, error: err.message });
  }
}
,

getComments: async (req, res) => {
  try {
    const {post_id} = req.params;

    const [rows] = await commentModel.getCommentsByPost(post_id);

    // Parent comments
    const parents = rows.filter(c => c.parent_id === null);

    // Replies
    const replies = rows.filter(c => c.parent_id !== null);

    // Build final structure
    const finalOutput = parents.map(parent => {
      const filteredReplies = replies
        .filter(r => r.parent_id === parent.id)
        .map(r => ({
          id: r.id,
          user_id: r.user_id,
          comment: r.comment,

          reply_user: {
            id: r.user_id,
            username: r.comment_username,
            avatar_url: r.comment_avatar
          },

          tag_user: r.tagged_user_id
            ? {
                id: r.tagged_user_id,
                username: r.tagged_username,
                avatar_url: r.tagged_avatar
              }
            : null
        }));

      return {
        id: parent.id,
        user_id: parent.user_id,
        comment: parent.comment,
        username: parent.comment_username,
        avatar_url: parent.comment_avatar,
        subcomments: filteredReplies   // <-- unlimited multiple replies
      };
    });

    res.json({
      status: true,
      comments: finalOutput
    });

  } catch (err) {
    res.status(500).json({ status: false, error: err.message });
  }
}


};
