import Tag from "../../models/admin/tag.model.js";
import pool from "../../config/db.js";

/* SHOW USER TAG ASSIGN PAGE */

export const userTagPage = async (req, res) => {

  const user_id = req.params.id;

  const tags = await Tag.getAllActive();

  const userTags = await Tag.getUserTags(user_id);
  
  res.render("admin/tags/assign", {
    user_id,
    tags,
    userTags
  });

};



/* ASSIGN TAG */

export const assignTag = async (req, res) => {

  const { user_id, tag_id, valid_days } = req.body;
  const AdminId = req.session.user.id;

  // ✅ Check user exists (direct DB query)
  const [[user]] = await pool.query(
    "SELECT id FROM users WHERE userid = ? LIMIT 1",
    [user_id]
  );
  console.log(user.id);
  if (user.length === 0) {
    return res.status(400).json({
      status: false,
      message: "Invalid user_id"
    });
  }

  

  // ✅ Proceed if valid
  const result = await Tag.assignTag(
    user.id,
    tag_id,
    valid_days,
    AdminId
  );

  res.json(result);
};
export const removeTag = async (req, res) => {

  const { user_id, tag_id } = req.body;

  await Tag.removeTag(user_id, tag_id);

  res.json({ success: true });

};