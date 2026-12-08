import cron from "node-cron";
import db from "../config/db.js";
import RoomRewardModel from "../models/roomRewardModel.js";
import { processAgencySalaryJob } from "./agencySalaryJob.js";

// Runs every day at 23:00 (11 PM)
cron.schedule("* * * * *", async () => {

   console.log("Cron running at:", new Date());

  try {

    const [rooms] = await db.query(`SELECT id FROM rooms`);

    for (const room of rooms) {

      const total =
        await RoomRewardModel.getTodayRoomTotal(room.id);

      if (total > 100) {

        const alreadyGiven =
          await RoomRewardModel.isBonusGiven(room.id);

        if (!alreadyGiven) {

          const extra = total - 2000000;
          const bonus = Math.floor(extra * 0.35);

          const host =
            await RoomRewardModel.getRoomHost(room.id);

          if (!host) continue;

          await RoomRewardModel.creditHostWallet(
            host.host_id,
            bonus
          );

          await RoomRewardModel.insertReward({
              room_id: room.id,
              total_gifting: total,
              bonus_amount: bonus
            });
          console.log(`Bonus given to room ${room.id}`);
        }
      }
    }

  } catch (err) {
    console.error("Cron error:", err);
  }

});
cron.schedule(
  "* * * * *",
  async () => {

    console.log(
      "Running agency salary job..."
    );

    await processAgencySalaryJob();

  },
  {
    timezone: "Asia/Kolkata"
  }
);