// models/level.model.js

import db from "../config/db.js";

class userLevelModel {

  static async getLevelPageData(userId) {

    // 1️⃣ Get User Basic Info
    const [[user]] = await db.query(
      `SELECT id, level, exp_points 
       FROM users 
       WHERE id = ?`,
      [userId]
    );

    if (!user) {
      throw new Error("User not found");
    }

    // 2️⃣ Get All Level Config Data
    const [configs] = await db.query(
      `SELECT *
       FROM level_master_config
       ORDER BY level ASC`
    );

    // 3️⃣ Prepare Response Structure
    const response = {
      user_info: {
        id: user.id,
        level: user.level,
        exp_points: user.exp_points,
        next_level_exp: 0,
        remaining_exp: 0
      },

      level_list: [],                // ✅ ADDED
      privileged_functions: [],
      entrance_show: [],
      privileged_gifts: [],
      profile_frames: [],
      cars: [],
      monthly_rewards: []
    };

    configs.forEach(item => {

      switch (item.type) {

        case "exp_requirement":

          // Mark locked / unlocked
         response.level_list.push({
            level: item.level,
            icon: item.icon,                     // ✅ ADDED
            exp_required: item.value_bigint,
            is_unlocked: user.level >= item.level,
            is_current: user.level === item.level // ✅ highlight current
          });

          // calculate next level exp
          if (item.level === user.level + 1) {
            response.user_info.next_level_exp = item.value_bigint;
            response.user_info.remaining_exp =
              item.value_bigint - user.exp_points;
          }

          break;

        case "privileged_function":
          response.privileged_functions.push(item);
          break;

        case "entrance_effect":
          response.entrance_show.push(item);
          break;

        case "privileged_gift":
          response.privileged_gifts.push(item);
          break;

        case "profile_frame":
          response.profile_frames.push(item);
          break;

        case "car":
          response.cars.push(item);
          break;

        case "monthly_reward":
          response.monthly_rewards.push(item);
          break;
      }

    });

    return response;
  }

}

export default userLevelModel;