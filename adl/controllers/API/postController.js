import {
  createPostService,
  getPostsByUserService,
  getSinglePostService,
  deletePostService
} from "../../models/postModel.js";

import {
  sendPushNotification,
  sendTopicNotification
} from "../../helpers/notification.helper.js";

import commentModel from "../../models/commentModel.js";
import { getUserById } from "../../models/usersModel.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";


export const createPostController = async (req, res) => {
  try {
    if (!req.body.images || req.body.images.length === 0) {
      return res.status(400).json({
        status: false,
        message: "At least 1 image is required"
      });
    }

    const data = await createPostService(req.body);
    const post_id = data.post_id;
    const user_id = req.body.user_id;

    const userData = await getUserById(user_id);
    const fullname = userData.username;

    const template_key = "new_post";

    const template =
      await NotificationTemplateModel.getByTemplateKey(template_key);

    const { titles, descriptions } = parseNotificationTemplate(template, {
      username: fullname
    });

    await sendTopicNotification({
      topic: `follower_${user_id}`,
      title: titles,
      body: descriptions,
      data: {
        type: "post",
        room_id: String(post_id),
        event: "new_post"
      }
    });

    const fullPost = await getSinglePostService(post_id);

    req.io.emit("home:new_post", {
      post: fullPost
    });

    return res.json({
      status: true,
      message: "Post created successfully",
      post_id: data.post_id
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
};


export const getPostsByUserController = async (req, res) => {
  try {
    const { user_id } = req.params;

    const posts = await getPostsByUserService(user_id);

    return res.json({
      status: true,
      posts
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
};


export const getSinglePostController = async (req, res) => {
  try {
    const { post_id, user_id } = req.params;

    const post = await getSinglePostService(post_id, user_id);

    if (!post) {
      return res.status(404).json({
        status: false,
        message: "Post not found"
      });
    }

    const [rows] = await commentModel.getCommentsByPost(post_id);

    const parents = rows.filter(c => c.parent_id === null);
    const replies = rows.filter(c => c.parent_id !== null);

    const formattedComments = parents.map(parent => {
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
        subcomments: filteredReplies
      };
    });

    return res.json({
      status: true,
      post,
      comments: formattedComments
    });

  } catch (err) {
    console.error(err);

    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
};


/**
 * DELETE POST
 */
export const deletePostController = async (req, res) => {
  try {
    const { user_id,post_id } = req.body;
    if (!post_id) {
      return res.status(400).json({
        status: false,
        message: "Post ID is required"
      });
    }
    // Validate user ID
    if (!user_id) {
      return res.status(400).json({
        status: false,
        message: "User ID is required"
      });
    }
    // Delete only if the post belongs to this user
    const result = await deletePostService(post_id, user_id);

    if (!result || result.affectedRows === 0) {
      return res.status(404).json({
        status: false,
        message: "Post not found or you are not authorized to delete this post"
      });
    }

    // Notify all connected clients
    if (req.io) {
      req.io.emit("home:post_deleted", {
        post_id: String(post_id)
      });
    }

    return res.json({
      status: true,
      message: "Post deleted successfully",
      post_id: post_id
    });

  } catch (err) {
    console.error("Delete post error:", err);

    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
};