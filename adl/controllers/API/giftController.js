import dotenv from "dotenv";
dotenv.config();
import pool from "../../config/db.js";
import { GiftModel } from "../../models/giftsModel.js";
import { deductDiamonds, deductgolds,getWalletByUser } from "../../models/UserWalletModel.js";
import { getUserById,addUserExp,logUserExp } from "../../models/usersModel.js";
import RoomRewardModel from "../../models/roomRewardModel.js";
import {
  insertGiftPurchase,
  getGiftPurchaseById,
  insertGiftTransaction,
  getGiftById
} from "../../models/GiftTransactionModel.js";
import ShopModel from "../../models/shopModel.js";

import { RoomService } from "../../models/roomModel.js";
import { PKModel } from "../../models/pkModel.js";
import { PKController } from "./pkController.js";
import {
  getUserAgency,
  creditAgency,
  creditAdmin,
  creditUser,
  goldcreditUser
} from "../../models/giftMangeModel.js";

import FamilyModel from "../../models/familyModel.js";
import agencyModel from "../../models/agencyModel.js";

/* ======================
   SETTINGS HELPER
====================== */
async function getSetting(key, defaultValue = "") {
  try {
    const [rows] = await pool.query(
      "SELECT setting_value FROM admin_settings WHERE setting_key = ?",
      [key]
    );
    return rows[0] ? rows[0].setting_value : defaultValue;
  } catch (err) {
    console.error(`Error fetching setting ${key}:`, err);
    return defaultValue;
  }
}

async function getAllSettings() {
  try {
    const [charismaRatio, minimumWithdrawalAmount, superbeansRate] = await Promise.all([
      getSetting("charisma_ratio", "10"),
      getSetting("minimum_withdrawal_amount", "0"),
      getSetting("superbeans_rate", "1000")
    ]);

    return {
      charisma_ratio: Number(charismaRatio),
      minimum_withdrawal_amount: Number(minimumWithdrawalAmount),
      superbeans_rate: Number(superbeansRate)
    };
  } catch (err) {
    console.error("Error fetching all settings:", err);
    return {
      charisma_ratio: 10,
      minimum_withdrawal_amount: 0,
      superbeans_rate: 1000
    };
  }
}

// new code with is_lucky
const luckyGiftCounter = new Map();

//   const sender_id = socket.userId;
//   const { room_id, gift_id, host_id, receiver_id, category_id } = data;

//   if (!Array.isArray(receiver_id) || receiver_id.length === 0) {
//     return socket.emit("gift:error", { message: "Receiver list is empty" });
//   }

//   const gift = await GiftModel.getRoomGiftById(gift_id);
//   if (!gift) {
//     return socket.emit("gift:error", { message: "Gift not found" });
//   }

//   const room = await RoomService.getRoomById({ room_id });
//   const purchaseData = await getGiftById(gift_id);
//   const senderData = await getUserById(sender_id);

//   const results = [];
//   const gift_coin = gift.coin_value;

//   let is_lucky = 0;
//   if (category_id == 7) {
//     is_lucky = 1;
//   }

//   // ================= LOOP RECEIVERS =================
//   for (const receiver_ids of receiver_id) {

//     // ================= PK UPDATE =================
//     const runningPK = await PKModel.getRunningByRoom(room_id);
//     if (runningPK) {
//       const pk_id = runningPK.id;

//       await PKModel.updatePkGiftValue(pk_id, receiver_ids, gift_coin);

//       const participant = await PKModel.getParticipant(pk_id, receiver_ids);

//       if (participant && participant.team) {
//         PKController.gift(io, {
//           room_id,
//           team: participant.team,
//           gift_value: gift_coin
//         });
//       }
//     }

//     // ================= SPLIT LOGIC =================
//     const agency_id = await getUserAgency(receiver_ids);
//     let agency_amount = 0;

//     let receiver_amount = Math.floor(gift_coin * 0.30);
//     let lucky_bonus = 0;
//     let admin_amount;
//     // ===== LUCKY RANGE PERCENT LOGIC =====
//     if (category_id == 7) {
//       const luckyRange = await GiftModel.getLuckyRangeByCoin(gift_coin);
//       if (luckyRange) {
//         const earningPercent = luckyRange.earning_percent;
//         lucky_bonus = Math.floor((gift_coin * earningPercent) / 100);
//         const remaining = gift_coin - lucky_bonus;
//         receiver_amount = Math.floor(remaining * 0.75);
//         admin_amount = remaining - receiver_amount;
//       } else {
//         admin_amount = Math.floor(gift_coin * 0.60);
//       }
//     } else {
//       admin_amount = Math.floor(gift_coin * 0.70);
//     }

//     // ================= CREDIT WALLET =================
//     await creditUser(receiver_ids, receiver_amount);

//     if (lucky_bonus > 0) {
//       await goldcreditUser(receiver_ids, lucky_bonus);
//     }

//     await creditAdmin(admin_amount);

//     // ================= DEDUCT FROM SENDER =================
//     await deductgolds(sender_id, gift_coin);

//     // ================= INSERT TRANSACTION =================
//     await insertGiftTransaction({
//       room_id,
//       sender_id,
//       receiver_id: receiver_ids,
//       gift_id,
//       diamonds_used: gift_coin,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       admin_amount,
//       lucky_bonus,
//       is_lucky
//     });

//     // ================= CHRISHMA MODE =================
//     if (room?.is_chrishma === 1) {
//       await RoomService.insertRoomChrishmaGift({
//         user_id: receiver_ids,
//         room_id,
//         gift_value: gift_coin
//       });
//     }

//     const receiverData = await getUserById(receiver_ids);

//     results.push({
//       receiver_id: receiver_ids,
//       receiverData,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       lucky_bonus,
//       admin_amount,
//       is_lucky
//     });
//   }

//   // ================= CHRISHMA LIST =================
//   let chrishma_list = [];
//   if (room?.is_chrishma === 1) {
//     chrishma_list = await RoomService.getRoomChrishmaList({ room_id });
//   }

//   // ================= MAIN EVENT =================
//   const total = await RoomRewardModel.getTodayRoomTotal(room_id);

//   io.to(`room:${room_id}`).emit("gift:received", {
//     room_id,
//     sender_id,
//     host_id,
//     gift_id,
//     diamonds: gift_coin,
//     purchaseData,
//     senderData,
//     receivers: results,
//     is_chrishma: room?.is_chrishma === 1,
//     chrishma_list,
//     is_lucky
//   });

//   const lastGift = await GiftModel.getLastGiftHistoryByRoom(room_id, sender_id);

//   if (lastGift) {
//     io.to(`room:${room_id}`).emit("room-gift-update", {
//       room_id,
//       gift: lastGift,
//       totalCounting: total
//     });
//   }
// }

// backup 12-03-2026
// export async function sendGiftController(io, socket, data) {

//   const sender_id = socket.userId;
//   const { room_id, gift_id, host_id, receiver_id, category_id } = data;

//   if (!Array.isArray(receiver_id) || receiver_id.length === 0) {
//     return socket.emit("gift:error", { message: "Receiver list is empty" });
//   }

//   const gift = await GiftModel.getRoomGiftById(gift_id);
//   if (!gift) {
//     return socket.emit("gift:error", { message: "Gift not found" });
//   }

//   const room = await RoomService.getRoomById({ room_id });
//   const purchaseData = await getGiftById(gift_id);
//   const senderData = await getUserById(sender_id);

//   const results = [];
//   const gift_coin = gift.coin_value;

//   let is_lucky = 0;
//   if (category_id == 7) {
//     is_lucky = 1;
//   }

//   // ================= LOOP RECEIVERS =================
//   for (const receiver_ids of receiver_id) {

//     // ================= PK UPDATE =================
//     const runningPK = await PKModel.getRunningByRoom(room_id);
//     if (runningPK) {

//       const pk_id = runningPK.id;

//       await PKModel.updatePkGiftValue(pk_id, receiver_ids, gift_coin);
//       const participant = await PKModel.getParticipant(pk_id, receiver_ids);
//       if (participant && participant.team) {
//         PKController.gift(io, {
//           room_id,
//           team: participant.team,
//           gift_value: gift_coin
//         });
//       }
//       }
//     // ================= SPLIT LOGIC =================
//     const agency_id = await getUserAgency(receiver_ids);
//     let agency_amount = 0;

//     let receiver_amount = Math.floor(gift_coin * 0.30);
//     let lucky_bonus = 0;
//     let admin_amount;

//     if (category_id == 7) {

//       const luckyRange = await GiftModel.getLuckyRangeByCoin(gift_coin);

//       if (luckyRange) {

//         const earningPercent = luckyRange.earning_percent;

//         lucky_bonus = Math.floor((gift_coin * earningPercent) / 100);

//         const remaining = gift_coin - lucky_bonus;

//         receiver_amount = Math.floor(remaining * 0.75);

//         admin_amount = remaining - receiver_amount;

//       } else {

//         admin_amount = Math.floor(gift_coin * 0.60);

//       }

//     } else {

//       admin_amount = Math.floor(gift_coin * 0.70);

//     }

//     // ================= CREDIT WALLET =================
//     await creditUser(receiver_ids, receiver_amount);

//     if (lucky_bonus > 0) {
//       await goldcreditUser(receiver_ids, lucky_bonus);
//     }

//     await creditAdmin(admin_amount);

//     // ================= FAMILY EXP SYSTEM =================
//     const senderFamily = await FamilyModel.getUserFamily(sender_id);
//     const receiverFamily = await FamilyModel.getUserFamily(receiver_ids);

//     if (
//       senderFamily &&
//       receiverFamily &&
//       senderFamily.family_id === receiverFamily.family_id
//     ) {

//       const exp = Math.floor(gift_coin / 100); // 100 coins = 1 exp

//       if (exp > 0) {
//         await FamilyModel.addFamilyExp(senderFamily.family_id, exp);
//       }

//     }

//     // ================= DEDUCT FROM SENDER =================
//     await deductgolds(sender_id, gift_coin);

//     // ================= INSERT TRANSACTION =================
//     await insertGiftTransaction({
//       room_id,
//       sender_id,
//       receiver_id: receiver_ids,
//       gift_id,
//       diamonds_used: gift_coin,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       admin_amount,
//       lucky_bonus,
//       is_lucky
//     });

//     // ================= CHRISHMA MODE =================
//     if (room?.is_chrishma === 1) {

//       await RoomService.insertRoomChrishmaGift({
//         user_id: receiver_ids,
//         room_id,
//         gift_value: gift_coin
//       });

//     }

//     const receiverData = await getUserById(receiver_ids);

//     results.push({
//       receiver_id: receiver_ids,
//       receiverData,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       lucky_bonus,
//       admin_amount,
//       is_lucky
//     });

//   }

//   // ================= CHRISHMA LIST =================
//   let chrishma_list = [];

//   if (room?.is_chrishma === 1) {
//     chrishma_list = await RoomService.getRoomChrishmaList({ room_id });
//   }

//   // ================= MAIN EVENT =================
//   const total = await RoomRewardModel.getTodayRoomTotal(room_id);

//   io.to(`room:${room_id}`).emit("gift:received", {
//     room_id,
//     sender_id,
//     host_id,
//     gift_id,
//     diamonds: gift_coin,
//     purchaseData,
//     senderData,
//     receivers: results,
//     is_chrishma: room?.is_chrishma === 1,
//     chrishma_list,
//     is_lucky
//   });

//   const lastGift = await GiftModel.getLastGiftHistoryByRoom(room_id, sender_id);

//   if (lastGift) {

//     io.to(`room:${room_id}`).emit("room-gift-update", {
//       room_id,
//       gift: lastGift,
//       totalCounting: total
//     });

//   }

// }

// new code with is_lucky
 // export async function sendGiftController(io, socket, data) {

//   const sender_id = socket.userId;
//   const { room_id, gift_id, host_id, receiver_id, category_id } = data;

//   if (!Array.isArray(receiver_id) || receiver_id.length === 0) {
//     return socket.emit("gift:error", { message: "Receiver list is empty" });
//   }

//   const gift = await GiftModel.getRoomGiftById(gift_id);
//   if (!gift) {
//     return socket.emit("gift:error", { message: "Gift not found" });
//   }

//   const room = await RoomService.getRoomById({ room_id });
//   const purchaseData = await getGiftById(gift_id);
//   const senderData = await getUserById(sender_id);

//   const results = [];
//   const gift_coin = gift.coin_value;

//   let is_lucky = category_id == 7 ? 1 : 0;

//   // ================= LOOP RECEIVERS =================
//   for (const receiver_ids of receiver_id) {

//     // ================= PK UPDATE =================
//     const runningPK = await PKModel.getRunningByRoom(room_id);

//     if (runningPK) {

//       const pk_id = runningPK.id;

//       await PKModel.updatePkGiftValue(pk_id, receiver_ids, gift_coin);

//       const participant = await PKModel.getParticipant(pk_id, receiver_ids);

//       if (participant && participant.team) {

//         PKController.gift(io, {
//           room_id,
//           team: participant.team,
//           gift_value: gift_coin
//         });

//       }
//     }

//     // ================= LUCKY SYSTEM =================

//     let lucky_bonus = 0;
//     let lucky_trigger = false;
//     let lucky_count = 0;

//     if (category_id == 7) {

//       const counterKey = `${sender_id}_${room_id}`;

//       let count = luckyGiftCounter.get(counterKey) || 0;

//       count++;

//       luckyGiftCounter.set(counterKey, count);

//       lucky_count = count;

//       if (count >= 2) {

//         const luckyRange = await GiftModel.getLuckyRangeByCoin(gift_coin);

//         if (luckyRange) {

//           const earningPercent = luckyRange.earning_percent;

//           lucky_bonus = Math.floor((gift_coin * earningPercent) / 100);

//         }

//         lucky_trigger = true;

//         luckyGiftCounter.set(counterKey, 0);

//         lucky_count = 0;
//       }
//     }

//     // ================= SPLIT LOGIC =================

//     const agency_id = await getUserAgency(receiver_ids);

//     let agency_amount = 0;

//     let receiver_amount = Math.floor(gift_coin * 0.30);

//     let admin_amount = Math.floor(gift_coin * 0.70);

//     // ================= CREDIT WALLET =================

//     await creditUser(receiver_ids, receiver_amount);

//     await creditAdmin(admin_amount);

//     // ================= FAMILY EXP SYSTEM =================

//     const senderFamily = await FamilyModel.getUserFamily(sender_id);
//     const receiverFamily = await FamilyModel.getUserFamily(receiver_ids);

//     if (
//       senderFamily &&
//       receiverFamily &&
//       senderFamily.family_id === receiverFamily.family_id
//     ) {

//       const exp = Math.floor(gift_coin / 100);

//       if (exp > 0) {
//         await FamilyModel.addFamilyExp(senderFamily.family_id, exp);
//       }
//     }

//     // ================= DEDUCT FROM SENDER =================

//     await deductgolds(sender_id, gift_coin);

//     // ================= INSERT TRANSACTION =================

//     await insertGiftTransaction({
//       room_id,
//       sender_id,
//       receiver_id: receiver_ids,
//       gift_id,
//       diamonds_used: gift_coin,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       admin_amount,
//       lucky_bonus,
//       is_lucky
//     });

//     // ================= CHRISHMA MODE =================

//     if (room?.is_chrishma === 1) {

//       await RoomService.insertRoomChrishmaGift({
//         user_id: receiver_ids,
//         room_id,
//         gift_value: gift_coin
//       });
//     }

//     const receiverData = await getUserById(receiver_ids);

//     results.push({
//       receiver_id: receiver_ids,
//       receiverData,
//       agency_id,
//       agency_amount,
//       receiver_amount,
//       admin_amount,
//       lucky_bonus,
//       lucky_trigger,
//       lucky_count,
//       is_lucky
//     });

//   }

//   // ================= CHRISHMA LIST =================

//   let chrishma_list = [];

//   if (room?.is_chrishma === 1) {
//     chrishma_list = await RoomService.getRoomChrishmaList({ room_id });
//   }

//   // ================= MAIN EVENT =================

//   const total = await RoomRewardModel.getTodayRoomTotal(room_id);

//   io.to(`room:${room_id}`).emit("gift:received", {
//     room_id,
//     sender_id,
//     host_id,
//     gift_id,
//     diamonds: gift_coin,
//     purchaseData,
//     senderData,
//     receivers: results,
//     is_chrishma: room?.is_chrishma === 1,
//     chrishma_list,
//     is_lucky
//   });
//   console.log('get results',results);
//   const lastGift = await GiftModel.getLastGiftHistoryByRoom(room_id, sender_id);

//   if (lastGift) {

//     io.to(`room:${room_id}`).emit("room-gift-update", {
//       room_id,
//       gift: lastGift,
//       totalCounting: total
//     });

//   }

// }
export async function sendGiftController(io, socket, data) {

  const sender_id = socket.userId;
  const { room_id, gift_id, host_id, receiver_id, category_id,combo_count } = data;

  // ================= FETCH SETTINGS =================
  const settings = await getAllSettings();
  const { charisma_ratio, minimum_withdrawal_amount, superbeans_rate } = settings;

  if (!Array.isArray(receiver_id) || receiver_id.length === 0) {
    return socket.emit("gift:error", { message: "Receiver list is empty" });
  }

  const gift = await GiftModel.getRoomGiftById(gift_id);
  if (!gift) {
    return socket.emit("gift:error", { message: "Gift not found" });
  }

  const room = await RoomService.getRoomById({ room_id });
  const purchaseData = await getGiftById(gift_id);
  const senderData = await getUserById(sender_id);

  const results = [];
  const gift_coin = gift.coin_value;
  const comboGiftCoin = gift_coin * Math.max(1, Number.parseInt(combo_count, 10) || 1);

  // ================= CONVERT GIFT TO SUPERBEANS =================
  const superbeans_earned = comboGiftCoin;
  
  // ================= CONVERT GIFT TO CHARISMA =================
  const charisma_earned = Math.floor(comboGiftCoin / charisma_ratio);

  let is_lucky = category_id == 7 ? 1 : 0;

  // ================= LOOP RECEIVERS =================
  for (const receiver_ids of receiver_id) {

    // ================= PK UPDATE =================
     console.log(receiver_ids,'get all receiver_ids');
    
     if (room?.is_chrishma === 1) {
        await RoomService.insertRoomChrishmaGift({
          user_id: receiver_ids,
          room_id,
          gift_value: Math.floor(comboGiftCoin / charisma_ratio) // Round down
        });
        }
    const runningPK = await PKModel.getRunningByRoom(room_id);
       await pool.query(`
            UPDATE users
            SET superbeans = superbeans + ?
            WHERE id = ?
          `, [comboGiftCoin, receiver_ids]);
         const [userRows] = await pool.query(
               `SELECT superbeans 
                 FROM users 
                 WHERE id = ? 
                 FOR UPDATE`,
                [receiver_ids]
            );

            if (!userRows.length) {
                throw new Error("Receiver not found");
            }
            const balanceBefore = Number(userRows[0].superbeans || 0);
            const balanceAfter = balanceBefore + Number(comboGiftCoin);
            await pool.query(
            `INSERT INTO superbeans_history
            (
                user_id,
                amount,
                balance_before,
                balance_after,
                transaction_type,
                reference_id,
                description
            )
            VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [
                receiver_ids,
                comboGiftCoin,
                balanceBefore,
                balanceAfter,
                'GIFT_RECEIVED',
                null, // gift transaction ID if available
                'SuperBeans received from gift'
            ]
        );
    if (runningPK) {

      const pk_id = runningPK.id;
      await PKModel.updatePkGiftValue(pk_id, receiver_ids, comboGiftCoin);
      const participant = await PKModel.getParticipant(pk_id, receiver_ids);
      if (participant && participant.team) {

        PKController.gift(io, {
          room_id,
          team: participant.team,
          gift_value: comboGiftCoin
        });

      }
    }

    // ================= LUCKY SYSTEM (UPDATED) =================

    let lucky_bonus = 0;
    let lucky_trigger = false;
    let lucky_count = 0;

    if (category_id == 7) {

      const counterKey = `${sender_id}_${room_id}`;
      let count = luckyGiftCounter.get(counterKey) || 0;
      count++;
      luckyGiftCounter.set(counterKey, count);

      lucky_count = count;

      if (count >= 2) {

        // 👉 STATIC MULTIPLIERS (same as admin matrix columns)
        const multipliers = [10,20,30,50,100,250];

        const randomMultiplier = multipliers[
          Math.floor(Math.random() * multipliers.length)
        ];

        // 👉 FETCH MATRIX VALUE (NEW)
        const [[matrixRow]] = await pool.query(`
          SELECT amount
          FROM earning_matrix
          WHERE coin = ? AND multiplier = ?
          LIMIT 1
        `, [gift_coin, randomMultiplier]);

        if (matrixRow) {
          lucky_bonus = Math.floor(matrixRow.amount);
        } else {
          lucky_bonus = 0;
        }

        lucky_trigger = true;

        luckyGiftCounter.set(counterKey, 0);
        lucky_count = randomMultiplier;
      }
    }

    // ================= SPLIT LOGIC =================

   // ================= AGENCY LOGIC (UPDATED) =================
    if (gift_coin > 0) {
      await addUserExp(receiver_ids, comboGiftCoin);
      await logUserExp({
        user_id: receiver_ids,
        sender_id,
        room_id,
        gift_id,
        gift_coin: comboGiftCoin,
        type: "gift_receive"
      });
      const [userRows] = await pool.query(
                `
                SELECT
                  id,
                  level,
                  exp_points,vip_level_id
                FROM users
                WHERE id = ?
                `,
                [receiver_ids]
              );
          if (userRows.length) {
            const user = userRows[0];
            const currentLevel = Number(user.level || 1);
            const currentExp = Number(user.exp_points || 0);
             const updatedExpPoints = currentExp + comboGiftCoin;
             const currentVipLevelId = Number(user.vip_level_id || 0);
              let newVipLevelId = currentVipLevelId;
              const [vipRows] = await pool.query(`
                SELECT id
                FROM vip_level
                WHERE status = 1
                  AND is_deleted = 0
                  AND amount <= ?
                ORDER BY amount DESC
                LIMIT 1
              `, [updatedExpPoints]);
              
             
              if (vipRows.length > 0) {
                newVipLevelId = vipRows[0].id;
              } else {
                newVipLevelId = 0;
              }
        
            let newLevel = currentLevel;
        
            while (true) {
                // Get next level config
                const [levelRows] = await pool.query(
                    `
                    SELECT level, value_bigint
                    FROM level_master_config
                    WHERE status = 1
                      AND type = 'exp_requirement'
                      AND level = ?
                    LIMIT 1
                    `,
                    [newLevel + 1]
                );
        
                if (!levelRows.length) {
                    // No next level exists
                    break;
                }
        
                const nextLevel = levelRows[0];
                const requiredExp = Number(nextLevel.value_bigint);
        
                if (currentExp >= requiredExp) {
                    newLevel++;
                } else {
                    break;
                }
            }
        
            // if (newLevel > currentLevel) {
                await pool.query(
                    `
                    UPDATE users
                    SET level = ?
                    WHERE id = ?
                    `,
                    [newLevel, receiver_ids]
                );
        
                io.to(`user_${receiver_ids}`).emit("user:level_up", {
                    old_level: currentLevel,
                    new_level: newLevel
                });
        
                console.log(
                    `User ${receiver_ids} level up ${currentLevel} -> ${newLevel}`
                );
            // }
        }
          
       
    }
    const agency = await agencyModel.getAgencyByUser(receiver_ids);
 
    let agency_id = agency ? agency.id : null;
    let agency_amount = 0;

    // base split
    let receiver_amount = Math.floor(comboGiftCoin);
    let admin_amount = Math.floor(comboGiftCoin * 0.70);
    // Gift-only agency commission from receiver share
    
     if (agency) {
      const agencyPercent = Number(agency.commission_percentage || 5);
      agency_amount = Math.floor(
        (receiver_amount * agencyPercent) / 100
           );
      receiver_amount = receiver_amount - agency_amount;
      console.log(agency_amount,'get agency_amount');
      const today = new Date().toISOString().slice(0, 10);

      await agencyModel.updateAgencyEarning({
        agencyId    : agency_id,
        date        : today,
        totalGift   : comboGiftCoin,
        agencyIncome: agency_amount,
        hostIncome  : receiver_amount
      });
        await pool.query(
              `UPDATE agency_wallet
               SET total_income = total_income + ?
               WHERE agency_id = ?`,
              [
                agency_amount,
                agency_id
              ]
            );
            
            
            // ==========================================
            // 2. Get updated total agency income
            // ==========================================
            const [walletRows] = await pool.query(
              `SELECT total_income
               FROM agency_wallet
               WHERE agency_id = ?
               LIMIT 1`,
              [agency_id]
            );
            
            const totalIncomeSuperBeans = Number(
              walletRows[0]?.total_income || 0
            );
            
            
            // ==========================================
            // 3. Get SuperBeans conversion rate
            // ==========================================
            const [rateRows] = await pool.query(
              `SELECT setting_value
               FROM admin_settings
               WHERE setting_key = 'superbeans_rate'
               LIMIT 1`
            );
            
            const superbeansRate = Number(
              rateRows[0]?.setting_value || 10000
            );
            
            if (superbeansRate <= 0) {
              throw new Error("Invalid SuperBeans rate");
            }
            
            
            // ==========================================
            // 4. Convert SuperBeans → Dollar
            // ==========================================
            const totalIncomeDollar =
              totalIncomeSuperBeans / superbeansRate;
              console.log(totalIncomeDollar,'get totalIncomeDollar');
            
            
            // ==========================================
            // 5. Find highest agency level achieved
            // ==========================================
            const [targetRows] = await pool.query(
              `SELECT
                  id,
                  target_name,
                  target_code,
                  level,
                  revenue_target,
                  commission_percentage
               FROM agency_target_master
               WHERE revenue_target <= ?
               ORDER BY revenue_target DESC
               LIMIT 1`,
              [totalIncomeDollar]
            );
            
            
            // ==========================================
            // 6. Update Agency Commission
            // ==========================================
            if (targetRows.length > 0) {
            
              const target = targetRows[0];
            
              await pool.query(
                `UPDATE agencies
                 SET commission_percentage = ?
                 WHERE id = ?`,
                [
                  target.commission_percentage,
                  agency_id
                ]
              );
            
              console.log(
                `Agency ${agency_id} upgraded to ${target.level}`
              );
            
              console.log(
                `Commission: ${target.commission_percentage}%`
              );
            }
              await agencyModel.updateHostEarning({
                userId: receiver_ids,
                agencyId: agency_id,
                date: today,
                    totalGift: comboGiftCoin,
                agencyShare: agency_amount,
                hostShare: receiver_amount
              });

      await pool.query(
        `
        INSERT INTO user_daily_stats (user_id, date, energy_points)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE energy_points = energy_points + ?
        `,
        [receiver_ids, today, comboGiftCoin, comboGiftCoin]
      );

      await pool.query(
        `
        INSERT INTO agency_stats (agency_id, date, total_energy, total_salary)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
          total_energy = total_energy + ?,
          total_salary = total_salary + ?
        `,
        [agency_id, today, comboGiftCoin, agency_amount, comboGiftCoin, agency_amount]
      );
    }

    // ================= CREDIT WALLET =================

    // await creditUser(receiver_ids, receiver_amount);

    await creditAdmin(admin_amount);

    // ================= FAMILY EXP SYSTEM =================

    const senderFamily = await FamilyModel.getUserFamily(sender_id);
    const receiverFamily = await FamilyModel.getUserFamily(receiver_ids);
    if (
      senderFamily &&
      receiverFamily &&
      senderFamily.family_id === receiverFamily.family_id
    ) {
     const exp = gift_coin;
      const data = {
                  family_id: receiverFamily.family_id,
                  sender_id: sender_id,
                  receiver_id: receiver_ids,
                  gift_coin: gift_coin,
                  exp_points: exp
                };
      if (exp > 0) {
          
         await FamilyModel.logGiftExp(data);
         await FamilyModel.addFamilyExp(senderFamily.family_id, exp);
         await pool.query(
              `UPDATE family_members 
               SET contribution = contribution + ? 
               WHERE user_id = ? AND family_id = ?`,
              [exp, sender_id, senderFamily.family_id]
            );
      }
    }

    // ================= DEDUCT FROM SENDER =================

    await deductgolds(sender_id, comboGiftCoin);
    await insertGiftTransaction({
      room_id,
      sender_id,
      receiver_id: receiver_ids,
      gift_id,
      diamonds_used: comboGiftCoin,
      agency_id,
      agency_amount,
      receiver_amount,
      admin_amount,
      lucky_bonus,
      is_lucky
    });

    // ================= CHRISHMA MODE =================

    if (room?.is_chrishma === 1) {

    //   await RoomService.insertRoomChrishmaGift({
    //     user_id: receiver_ids,
    //     room_id,
    //     gift_value: gift_coin
    //   });
    }

    const receiverData = await getUserById(receiver_ids);

    results.push({
      receiver_id: receiver_ids,
      receiverData,
      agency_id,
      agency_amount,
      receiver_amount,
      admin_amount,
      lucky_bonus,
      lucky_trigger,
      lucky_count,
      is_lucky,
      superbeans_earned,
      charisma_earned
    });

  }

  // ================= CHRISHMA LIST =================

  let chrishma_list = [];

  if (room?.is_chrishma === 1) {
    chrishma_list = await RoomService.getRoomChrishmaList({ room_id });
  }
  
   console.log(chrishma_list,'get chrishma_list');

  // ================= MAIN EVENT =================

  const total = await RoomRewardModel.getTodayRoomTotal(room_id);

  io.to(`room:${room_id}`).emit("gift:received", {
    room_id,
    sender_id,
    host_id,
    gift_id,
    diamonds: gift_coin,
    superbeans_earned,
    charisma_earned,
    purchaseData,
    senderData,
    receivers: results,
    is_chrishma: room?.is_chrishma === 1,
    chrishma_list,
    is_lucky,
    settings: {
      charisma_ratio,
      minimum_withdrawal_amount,
      superbeans_rate
    }
  });
  const lastGift = await GiftModel.getLastGiftHistoryByRoom(room_id, sender_id);

  if (lastGift) {

    io.to(`room:${room_id}`).emit("room-gift-update", {
      room_id,
      gift: lastGift,
      totalCounting: total
    });

  }

}


export async function purchaseGift(req, res) {
  try {// from auth middleware
    const {user_id, gift_id } = req.body;
    
    // ================= FETCH SETTINGS =================
    const settings = await getAllSettings();
    
    const gift = await GiftModel.getGiftById(gift_id);
    if (!gift) {
      return res.status(404).json({
        status: false,
        message: "Gift not found"
      });
    }

    // 2️⃣ Get wallet (safe default)
    const wallet = await getWalletByUser(user_id);
    const diamonds = wallet?.golds ?? 0;

    // 3️⃣ Check balance
    if (diamonds < gift.coin_value) {
      return res.status(400).json({
        status: false,
        message: "Insufficient Golds"
      });
    }

    // 4️⃣ Deduct diamonds (atomic)
    const deducted = await deductgolds(user_id, gift.coin_value);
    if (!deducted) {
      return res.status(400).json({
        status: false,
        message: "Wallet update failed"
      });
    }

    // 5️⃣ Save purchase history
    const purchaseId=await insertGiftPurchase({
      user_id,
      gift_id,
      diamonds_used: gift.coin_value
    });
    const purchaseData= await getGiftPurchaseById(purchaseId);
    
    // ================= CALCULATE SUPERBEANS =================
    const superbeans_earned = Math.floor(gift.coin_value / settings.superbeans_rate);
    
    // ================= CALCULATE CHARISMA =================
    const charisma_earned = Math.floor(gift.coin_value / settings.charisma_ratio);
    
    return res.json({
      status: true,
      message: "Gift purchased successfully",
      remaining_diamonds: diamonds - gift.coin_value,
      purchaseData,
      superbeans_earned,
      charisma_earned,
      settings
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
}
export async function applyItem(req, res){
  try {
    const { userId,item_id } = req.body;
    
    // ================= FETCH SETTINGS =================
    const settings = await getAllSettings();
    const { charisma_ratio, superbeans_rate } = settings;
    
    const item = await ShopModel.getItemById(item_id);
    if (!item) {
      return res.json({ 
        status:false, 
        message:"Item not found",
        settings
      });
    }

    const purchased = await ShopModel.checkPurchased(userId,item_id);

    if (!purchased) {
      return res.json({ 
        status:false, 
        message:"Item not purchased",
        settings
      });
    }

    // remove previous effect of same type
  
    await ShopModel.removeActiveEffect(userId,item.category_id);

    await ShopModel.applyEffect({
      user_id:userId,
      item_id:item_id,
      effect_type:item.category_id
    });

    res.json({
      status:true,
      message:"Effect applied successfully",
      settings: {
        charisma_ratio,
        superbeans_rate
      }
    });

  } catch (err) {
    console.error(err);
    res.json({
      status:false,
      message:"Apply failed"
    });

  }
}
export async function getGiftHistory(req, res) {
    try {
        const {
            userId,
            type = 1,
            filter = "all",
            limit = 20,
            offset = 0
        } = req.body;

        if (!userId) {
            return res.json({
                status: false,
                message: "User ID is required"
            });
        }

        // ================= FETCH SETTINGS =================
        const settings = await getAllSettings();

        const result = await GiftModel.getGiftHistory(
            userId,
            Number(type),
            filter,
            Number(limit),
            Number(offset)
        );

        // ================= CALCULATE CHARISMA FOR HISTORY =================
        if (result.history && Array.isArray(result.history)) {
            result.history = result.history.map(gift => ({
                ...gift,
                charisma_earned: Math.floor(gift.diamonds_used / settings.charisma_ratio),
                superbeans_earned: Math.floor(gift.diamonds_used / settings.superbeans_rate)
            }));
        }

        return res.json({
            status: true,
            message: "Gift history fetched successfully",
            ...result,
            settings
        });

    } catch (err) {
        console.error(err);

        return res.json({
            status: false,
            message: "Failed to fetch gift history"
        });
    }
}
export async function getUserSuperbeans(req, res) {
    try {
        const { userId } = req.params;

        if (!userId) {
            return res.status(400).json({
                status: false,
                message: "User ID is required"
            });
        }

        // ================= FETCH SETTINGS =================
        const settings = await getAllSettings();
        const { superbeans_rate, minimum_withdrawal_amount, charisma_ratio } = settings;

        const superbeans = await GiftModel.getUserSuperbeans(userId);

        // Ensure it's a number
        const totalSuperbeans = Number(superbeans || 0);

        // Convert superbeans to dollars using setting
        const dollarValue = totalSuperbeans / superbeans_rate;

        // Check if meets minimum withdrawal amount using setting
        const isWithdrawal = dollarValue >= minimum_withdrawal_amount;

        // ================= CALCULATE CHARISMA =================
        const totalCharisma = Math.floor(totalSuperbeans / charisma_ratio);

        return res.status(200).json({
            status: true,
            message: "Superbeans fetched successfully",
            superbeans: totalSuperbeans,
            dollar_value: `$${dollarValue.toFixed(2)}`,
            isWithdrawal,
            charisma: totalCharisma,
            settings: {
                superbeans_rate,
                minimum_withdrawal_amount,
                charisma_ratio
            }
        });

    } catch (err) {
        console.error("getUserSuperbeans Error:", err);

        return res.status(500).json({
            status: false,
            message: "Failed to fetch superbeans",
            error: err.message
        });
    }
}
export async function getSuperbeansHistory  (req, res) {
    try {
        const { userId } = req.params;
        const {
            page = 1,
            limit = 20,
            transaction_type
        } = req.query;

        if (!userId) {
            return res.status(400).json({
                success: false,
                message: "User ID is required"
            });
        }

        const pageNumber = Math.max(parseInt(page) || 1, 1);
        const limitNumber = Math.min(Math.max(parseInt(limit) || 20, 1), 100);
        const offset = (pageNumber - 1) * limitNumber;

        // ============================
        // Build WHERE condition
        // ============================
        let whereQuery = `WHERE user_id = ?`;
        const queryParams = [userId];

        if (transaction_type) {
            whereQuery += ` AND transaction_type = ?`;
            queryParams.push(transaction_type);
        }

        // ============================
        // Get total records
        // ============================
        const [countRows] = await pool.query(
            `SELECT COUNT(*) AS total
             FROM superbeans_history
             ${whereQuery}`,
            queryParams
        );

        const total = Number(countRows[0].total || 0);

        // ============================
        // Get history
        // ============================
        const [historyRows] = await pool.query(
            `SELECT
                id,
                user_id,
                amount,
                balance_before,
                balance_after,
                transaction_type,
                reference_id,
                description,
                created_at
             FROM superbeans_history
             ${whereQuery}
             ORDER BY id DESC
             LIMIT ? OFFSET ?`,
            [
                ...queryParams,
                limitNumber,
                offset
            ]
        );

        return res.status(200).json({
            success: true,
            message: "SuperBeans history fetched successfully",
            data: historyRows,
            pagination: {
                current_page: pageNumber,
                per_page: limitNumber,
                total_records: total,
                total_pages: Math.ceil(total / limitNumber)
            }
        });

    } catch (error) {
        console.error("Get SuperBeans History Error:", error);

        return res.status(500).json({
            success: false,
            message: "Something went wrong",
            error: error.message
        });
    }
};

