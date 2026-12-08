import db from "../config/db.js";

const ShopModel = {
    getItemById: async (id) => {
        const [rows] = await db.query(
        "SELECT * FROM gifts WHERE id=? AND status=1",
        [id]
        );
        return rows[0];
    },
    
    checkPurchased: async (userId,itemId) => {
        const [rows] = await db.query(
        "SELECT * FROM gift_purchase_transactions WHERE user_id=? AND gift_id=?",
        [userId,itemId]
        );
        return rows.length > 0;
    },
    
    removeActiveEffect: async (userId,type) => {
        await db.query(
        `UPDATE user_applied_effects
        SET status=0
        WHERE user_id=? AND effect_type=?`,
        [userId,type]
        );
    },
    applyEffect: async (data) => {
        await db.query(
        `INSERT INTO user_applied_effects
        (user_id,item_id,effect_type,status)
        VALUES (?,?,?,1)`,
        [
        data.user_id,
        data.item_id,
        data.effect_type
        ]
        );
    
    },
     getAllApplyItem: async (id) => {
        const [rows] = await db.query(
        "SELECT * FROM user_applied_effects WHERE user_id = ? AND status=1",
        [id]
        );
        return rows;
    },
};

export default ShopModel;