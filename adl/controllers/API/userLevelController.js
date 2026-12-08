// controllers/level.controller.js

import userLevelModel from "../../models/userLevelModel.js";

class LevelController {

  static async getLevelPage(req, res) {
    try {

      const { userId } = req.params;

      const data = await userLevelModel.getLevelPageData(userId);

      return res.json({
        status: true,
        message: "Level data fetched successfully",
        data
      });

    } catch (error) {
      console.error("Level Controller Error:", error);
      return res.status(500).json({
        status: false,
        message: "Internal server error"
      });
    }
  }

}

export default LevelController;