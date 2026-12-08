import NoticeModel from "../../models/notice.model.js";

class AdminNoticeController {

  // 🔹 Show topic list
  static async listTopics(req, res) {
    const topics = await NoticeModel.getAllTopics();
    res.render("admin/pages/notice/topic_list", { topics });
  }

  // 🔹 Show create form
  static async createForm(req, res) {
    res.render("admin/pages/notice/create_topic");
  }

  // 🔹 Create topic
 static async createTopic(req, res) {
  try {
    const { topic_name, message } = req.body;
    if (!topic_name || !message) {
      req.toast("error", "All fields required");
      return res.redirect("back");
    }
    const LatestTopic = await NoticeModel.getLatestTopic();
    let convId;
     if (!LatestTopic || !LatestTopic.id) {
      convId = Math.floor(100000 + Math.random() * 900000);
    } else {
      convId = LatestTopic.id + 1;
    }

    await NoticeModel.createTopicNotice(convId, topic_name, message);
    req.toast("success", "Topic created successfully");
    res.redirect("/admin/topics");
  } catch (error) {
    console.error(error);
    req.toast("error", "Something went wrong");
    res.redirect("back");
  }
}
  // 🔹 View messages
  static async viewMessages(req, res) {
    const { id } = req.params;

    const messages = await NoticeModel.getTopicMessages(id);

    res.render("admin/pages/notice/topic_messages", {
      conversationId: id,
      messages
    });
  }
  static async deleteTopic(req, res) {
  try {

    const { id } = req.body;

    if (!id) {
      return res.json({
        status: false,
        message: "Topic ID required"
      });
    }

    await NoticeModel.deleteTopic(id);

    return res.json({
      status: true,
      message: "Topic deleted successfully"
    });

  } catch (error) {
    console.error(error);
    return res.json({
      status: false,
      message: "Delete failed"
    });
  }
}

  // 🔹 Send additional message
  static async sendMessage(req, res) {
    const { id } = req.params;
    const { message } = req.body;

    await NoticeModel.sendTopicMessage(id, message);

    res.redirect(`/admin/topics/${id}/messages`);
  }
}

export default AdminNoticeController;