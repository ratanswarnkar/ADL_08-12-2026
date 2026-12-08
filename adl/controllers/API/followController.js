import { toggleFollowService,getFollowersWithNameService,getFollowingWithNameService } from "../../models/followModel.js";
import { getSinglePostService} from "../../models/postModel.js";
import { getUserById } from "../../models/usersModel.js";
import { getFriendListWithUserDetails } from "../../models/friendModel.js";
import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";
import { addVisitorService,getVisitorCountService,getVisitorsService } from "../../models/visitorModel.js";
import db from "../../config/db.js";
export const toggleFollowController = async (req, res) => {
    const { user_id, follower_id, post_id } = req.body;

    // Step 1: Toggle follow
    const result = await toggleFollowService(user_id, follower_id);

    // ✅ Step 2: FRIEND LOGIC USING RAW QUERY
    try {
        if (result.followed) {

            // 🔍 Check mutual follow using raw SQL
            const [mutual] = await db.query(`
                SELECT 1 
                FROM followers f1
                INNER JOIN followers f2 
                    ON f1.user_id = f2.follower_id 
                    AND f1.follower_id = f2.user_id
                WHERE f1.user_id = ? AND f1.follower_id = ?
                LIMIT 1
            `, [user_id, follower_id]);

            if (mutual.length > 0) {

                // 🔍 Check if already friends
                const [exists] = await db.query(`
                    SELECT 1 
                    FROM friends 
                    WHERE user_id = ? AND friend_id = ?
                    LIMIT 1
                `, [user_id, follower_id]);

                if (exists.length === 0) {
                    // ✅ Insert both sides
                    await db.query(`
                        INSERT INTO friends (user_id, friend_id)
                        VALUES (?, ?), (?, ?)
                    `, [user_id, follower_id, follower_id, user_id]);
                }
            }

        } else {
            // ❌ Unfollow → remove friendship
            await db.query(`
                DELETE FROM friends 
                WHERE (user_id = ? AND friend_id = ?) 
                   OR (user_id = ? AND friend_id = ?)
            `, [user_id, follower_id, follower_id, user_id]);
        }

    } catch (e) {
        console.error("Friend logic error:", e.message);
    }

    // Step 3: Your existing logic (UNCHANGED)
    const fullPost = await getSinglePostService(post_id, user_id);

    const userData = await getUserById(user_id);
    const fullname = userData.username;

    const followData = await getUserById(follower_id);
    const fcm_tokens = followData.fcm_token;

    const template_key = 'new_follower';
    const template = await NotificationTemplateModel.getByTemplateKey(template_key);

    const { titles, descriptions } = parseNotificationTemplate(template, {
        username: fullname
    });

    const template_title = titles;
    const template_description = descriptions;

    await sendPushNotification({
        token: fcm_tokens,
        title: template_title,
        body: template_description,
        data: {
            type: "follow",
            follower_id: follower_id // ✅ fixed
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
        message: result.followed ? "Followed" : "Unfollowed",
        data: result
    });
};
export const getFollowersWithName=async(req, res)=>{
    try{
        const{user_id}=req.params;
         const getFollowers =await getFollowersWithNameService(user_id);
         const getFollowing =await getFollowingWithNameService(user_id);
         const getFriend=await getFriendListWithUserDetails(user_id);
          const visitors = await getVisitorsService(user_id);
 
         res.status(200).json({
             status:true,
             message:"Followers fetch successfully",
             followers:getFollowers,
             followings:getFollowing,
             friends:getFriend,
             visitors:visitors
         });
    }catch (err) {
        res.status(500).json({ status: false, message: err.message });
    }
}
export const getFollowingWithName=async(req, res)=>{
    try{
        const{user_id}=req.params;
       
         const getFollowers =await getFollowingWithNameService(user_id);
         res.status(200).json({
             status:true,
             message:"Following fetch successfully",
             data:getFollowers
         });
    }catch (err) {
        res.status(500).json({ status: false, message: err.message });
    }
}

