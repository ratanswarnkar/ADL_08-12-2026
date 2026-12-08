import FamilyHistory from "../../models/familyHistoryModel.js";


// ✅ Format function (IMPORTANT)
const formatHistory = (item) => {
  const actor = item.actor_name || "Someone";
  const target = item.target_name || "User";
  const meta = item.meta ? JSON.parse(item.meta) : {};

  let action = "";
  let message = "";

  switch (item.action_type) {

    case "CREATE_FAMILY":
      action = "created";
      message = `${actor} created the family`;
      break;

    case "JOIN":
      action = "joined";
      message = `${target} joined the family`;
      break;

    case "JOIN_APPROVED":
      action = "approved";
      message = `${actor} approved ${target}'s request, welcome!`;
      break;

    case "QUIT":
      action = "quit";
      message = `${actor} left the family`;
      break;

    case "REMOVE_MEMBER":
      action = "removed";
      message = `${actor} removed ${target} from family`;
      break;

    case "ROLE_CHANGE":
      if (meta.role === "manager") {
        action = "appointed";
        message = `${actor} appointed ${target} as Manager`;
      } else if (meta.role === "admin") {
        action = "promoted";
        message = `${actor} promoted ${target} to Admin`;
      } else {
        action = "demoted";
        message = `${actor} made ${target} an ordinary member`;
      }
      break;

    default:
      action = "activity";
      message = "Activity performed";
  }

  return {
    actor: {
      id: item.actor_id,
      name: item.actor_name,
      profile_image: item.actor_image
    },
    target: {
      id: item.target_id,
      name: item.target_name,
      profile_image: item.target_image
    },
    action,
    meta,
    message,
    created_at: item.created_at
  };
};


// ✅ Get History API
export const getFamilyHistory = async (req, res) => {
  try {
    const { family_id } = req.params;
    const limit = parseInt(req.query.limit) || 20;
    const offset = parseInt(req.query.offset) || 0;

    const history = await FamilyHistory.getFamilyHistory(
      family_id,
      limit,
      offset
    );

    const formatted = history.map(formatHistory);

    res.json({
      status: true,
      data: formatted
    });

  } catch (error) {
    res.status(500).json({
      status: false,
      message: error.message
    });
  }
};