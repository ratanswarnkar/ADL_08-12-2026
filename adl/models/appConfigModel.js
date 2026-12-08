import db from "../config/db.js";

export const appConfigModel = {
  async getAppConfig() {
    const [rows] = await db.query(
      "SELECT *  FROM app_config "
    );
    return rows;
  },
  async getFamilyTask() {
    const [rows] = await db.query(
      "SELECT *  FROM  family_tasks "
    );
    return rows;
  },
  async getFamilyRules() {
    const [rows] = await db.query(
      "SELECT *  FROM  family_rules "
    );
    return rows;
  },
  async getTag() {
    const [rows] = await db.query(
      "SELECT *  FROM tags"
    );
    return rows;
  },
  
  async getconnectedRequirment() {
    const [rows] = await db.query(
      "SELECT *  FROM call_connected_rquirement WHERE status='1'"
    );
    return rows;
  },
  async getVoiceTexts() {
    const [rows] = await db.query(
      "SELECT *  FROM voice_sentences "
    );
    return rows;
  },
  
   async getProfileBg() {
    const [rows] = await db.query(
      "SELECT *  FROM profileBg "
    );
    return rows;
  },
  async getPaymentType() {
    const [rows] = await db.query(
      "SELECT *  FROM payment_types WHERE status='1'"
    );
    return rows;
  },
  async getEcommeceBanner() {
    const [rows] = await db.query(
      "SELECT *  FROM ecommerce_banners WHERE status='1'"
    );
    return rows;
  },
};
