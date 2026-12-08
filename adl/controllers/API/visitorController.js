import { addVisitorService,getVisitorCountService,getVisitorsService } from "../../models/visitorModel.js";
import { getUserById } from "../../models/usersModel.js";
import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";

export const addVisitorController = async (req, res) => {
//   try {
    const { user_id, visitor_id } = req.body;
    
    await addVisitorService(user_id, visitor_id);
       const userData=await getUserById(user_id);
        const fullname=userData.username;
        const followData=await getUserById(visitor_id);
        const fcm_tokens=followData.fcm_token;
        const template_key='profile_visit';
        const template = await NotificationTemplateModel.getByTemplateKey(template_key);
        const { titles, descriptions } = parseNotificationTemplate(template, {
              username:fullname
            });
            const template_title = titles;
            const template_description = descriptions;
            // for (let i=0; i<100; i++){
            await sendPushNotification({
                    token: fcm_tokens,
                    title: template_title,
                    body: template_description,
                    data: {
                      type: "postlike",
                      follower_id:"postlike"
                    }
                  });
            // }
    res.json({
      status: true,
      message: "Visitor recorded successfully"
    });

//   } catch (err) {
//     res.status(500).json({
//       status: false,
//       message: err.message,
//     });
//   }
};

export const getVisitorsController = async (req, res) => {
  try {
    const { user_id } = req.params;

    const visitors = await getVisitorsService(user_id);
    const count = await getVisitorCountService(user_id);

    res.json({
      status: true,
      total_visitors: count,
      visitors
    });

  } catch (err) {
    res.status(500).json({
      status: false,
      message: err.message,
    });
  }
};
