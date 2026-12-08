import db from "../config/db.js";

class Family {
 static async checkFamilyByHead(owner_id) {
  const [rows] = await db.query(
    "SELECT id FROM families WHERE head_id = ? LIMIT 1",
    [owner_id]
  );
  return rows[0];
}

static async createFamily(name, logo, description, owner_id, type, family_create_cost,family_code) {
  const [result] = await db.query(
    "INSERT INTO families (name, logo, description, head_id, type, golds,familyid) VALUES (?,?,?,?,?,?,?)",
    [name, logo, description, owner_id, type, family_create_cost,family_code]
  );
  return result;
}
  
  
  static async getFamilyById(family_id) {

    const [rows] = await db.query(
      "SELECT * FROM families WHERE id = ?",
      [family_id]
    );

    return rows[0];
  }
  
  static async addFamilyExp(family_id, exp) {

    await db.query(
      "UPDATE families SET exp_points = exp_points + ? WHERE id = ?",
      [exp, family_id]
    );

  }
  
  static async updateFamilyLevel(family_id, level) {

    await db.query(
      "UPDATE families SET level = ? WHERE id = ?",
      [level, family_id]
    );

  }
  
  static async getFamilyLevel(exp) {

    const [rows] = await db.query(
      `SELECT level
       FROM family_levels
       WHERE required_exp <= ?
       ORDER BY level DESC
       LIMIT 1`,
      [exp]
    );

    return rows[0];

  }
  
    static async logGiftExp(data) {

    await db.query(
      `INSERT INTO family_exp_logs
       (family_id, sender_id, receiver_id, gift_coin, exp_points, created_at)
       VALUES (?,?,?,?,?,NOW())`,
      [
        data.family_id,
        data.sender_id,
        data.receiver_id,
        data.gift_coin,
        data.exp_points
      ]
    );

  }
  
  
  static async addFamilyMember(family_id, user_id, role = "member",status="pending") {
      const [result] = await db.query(
        `INSERT INTO family_members (family_id, user_id, role,status)
         VALUES (?, ?, ?,?)`,
        [family_id, user_id, role,status]
      );
      await db.query(
        `UPDATE families 
         SET members_count = members_count + 1 
         WHERE id = ?`,
        [family_id]
      );
      await db.query(
        `UPDATE users 
         SET family_id = ?
         WHERE id = ?`,
        [family_id,user_id]
      );
      return result;
    }
    
  static async checkMembers(family_id, user_id) {
      const [rows] = await db.query(
        `SELECT * FROM family_members 
         WHERE family_id = ? AND user_id = ? AND is_deleted = '0'`,
        [family_id, user_id]
      );
      return rows[0];
    }

static async checkMember(family_id, user_id) {

  // check family type
  const [familyRows] = await db.query(
    `SELECT type FROM families WHERE id = ? `,
    [family_id]
  );

  if (familyRows.length === 0) {
    return null;
  }

  const familyType = familyRows[0].type;

  // decide status
  const status = familyType === "private" ? "pending" : "approved";

  // check if already member
  const [rows] = await db.query(
    `SELECT * FROM family_members 
     WHERE family_id = ? AND user_id = ? AND is_deleted = '0'`,
    [family_id, user_id]
  );

  if (rows.length > 0) {
    return rows[0];
  }

  // insert member with status
  const [result] = await db.query(
    `INSERT INTO family_members (family_id, user_id, status)
     VALUES (?,?,?)`,
    [family_id, user_id, status]
  );

  return {
    id: result.insertId,
    family_id,
    user_id,
    status
  };

}
        
        
  static async getUserFamily(user_id) {
    const [rows] = await db.query(
      `SELECT family_id 
       FROM family_members
       WHERE user_id = ? AND is_deleted = '0'
       LIMIT 1`,
      [user_id]
    );

    return rows[0];
  }
  static async addFamilyExp(family_id, exp) {

    await db.query(
      `UPDATE families
       SET exp_points = exp_points + ?
       WHERE id = ?`,
      [exp, family_id]
    );

  }
  static async getFamilyList(limit = 20, offset = 0) {
      const [rows] = await db.query(
        `SELECT 
            f.id,
            f.name,
            f.logo,
            f.level,
            f.exp_points,
            f.members_count,
            f.max_members,
            u.name AS owner_name
         FROM families f
         LEFT JOIN users u ON u.id = f.head_id
         ORDER BY f.exp_points DESC
         LIMIT ? OFFSET ?`,
        [limit, offset]
      );
    
      return rows;
    
    }
 static async getUserFamilyDetails(user_id) {
  // 1️⃣ Get family details + level details
  const [familyRows] = await db.query(
    `SELECT 
        f.id AS family_id,
        f.name AS family_name,
        f.level,
        f.exp_points,
        f.head_id,
        f.max_members,
        f.members_count,
        f.family_announcement,
         f.description AS familyTag,

        fl.id AS level_id,
        fl.level,
        fl.required_exp,
        fl.max_members AS level_max_members,

        u.id AS owner_id,
        u.username AS owner_name,
        u.avatar_url AS owner_avatar

     FROM family_members fm
     JOIN families f ON f.id = fm.family_id

     LEFT JOIN family_levels fl 
        ON fl.id = f.level

     LEFT JOIN users u 
        ON u.id = f.head_id

     WHERE fm.user_id = ? AND fm.is_deleted = '0'
     LIMIT 1`,
    [user_id]
  );
  if (!familyRows.length) {
    return null;
  }
  const family = familyRows[0];
  // 2️⃣ Get family members list
  const [members] = await db.query(
    `SELECT
        fm.*,
        u.username,
        u.avatar_url,
        u.level
     FROM family_members fm
     JOIN users u ON u.id = fm.user_id
     WHERE fm.family_id = ? AND fm.is_deleted = '0'
     ORDER BY fm.role DESC, fm.joined_at ASC`,
    [family.family_id]
  );
  // 3️⃣ Attach members list
  family.members = members;
  return family;
}
 static async getFamilyDetailsByHead(head_id) {

  // 1️⃣ Get family details + level + owner
  const [familyRows] = await db.query(
    `SELECT 
        f.id,
        f.name,
        f.level,
        f.exp_points,
        f.head_id,
        f.max_members,
        f.members_count,
        f.family_announcement,
        f.description AS familyTag,
        fl.id AS level_id,
        fl.level,
        fl.required_exp,
        fl.max_members AS level_max_members,
        u.id AS owner_id,
        u.username AS owner_name,
        u.avatar_url AS owner_avatar
     FROM families f
     LEFT JOIN family_levels fl 
        ON fl.id = f.level
     LEFT JOIN users u 
        ON u.id = f.head_id
     WHERE f.head_id = ?
     LIMIT 1`,
    [head_id]
  );

  // ❌ No family
  if (!familyRows.length) {
    return null;
  }

  const family = familyRows[0];

  // 2️⃣ Get members list (SAME as your function)
      const [members] = await db.query(
        `SELECT
            fm.*,
            u.username,
            u.avatar_url,
            u.level
    
         FROM family_members fm
         JOIN users u ON u.id = fm.user_id
         WHERE fm.family_id = ? AND fm.is_deleted = '0'
         ORDER BY fm.role DESC, fm.joined_at ASC`,
        [family.family_id]
      );

  // 3️⃣ Attach members
  family.members = members;

  return family;
}
  static async removeFamilyMember(family_id, user_id) {
      const [result] = await db.query(
        `DELETE FROM family_members
         WHERE family_id = ? AND user_id = ?`,
        [family_id, user_id]
      );
     return result.affectedRows > 0;
   }
    static async updateFamilyMemberStatus(family_id, user_id) {
      const [result] = await db.query(
        `UPDATE family_members SET status='approved'
         WHERE family_id = ? AND user_id = ?`,
        [family_id, user_id]
      );
     return result.affectedRows > 0;
   }
   
   
    static async getByIdForUpdate(family_id) {
    const [rows] = await db.query(
      "SELECT * FROM families WHERE id = ? FOR UPDATE",
      [family_id]
    );
    return rows[0];
  }
    static async updateFamily(family_id, data) {
    const fields = [];
    const values = [];

    if (data.name) {
      fields.push("name = ?");
      values.push(data.name);
    }

    if (data.logo) {
      fields.push("logo = ?");
      values.push(data.logo);
    }

    if (data.description) {
      fields.push("description = ?");
      values.push(data.description);
    }

    if (data.type) {
      fields.push("type = ?");
      values.push(data.type);
    }
    if (data.family_announcement) {
      fields.push("family_announcement = ?");
      values.push(data.family_announcement);
    }

    if (fields.length === 0) return false;

    values.push(family_id);

    await db.query(
      `UPDATE families SET ${fields.join(", ")} WHERE id = ?`,
      values
    );

    return true;
  }
    static async getMembersByStatus(family_id, status) {
      const [rows] = await db.query(
        `SELECT 
            fm.user_id,
            fm.role,
            fm.status,
            u.name,
            u.avatar_url
         FROM family_members fm
         JOIN users u ON u.id = fm.user_id
         WHERE fm.family_id = ? AND fm.status = ? AND fm.is_deleted = '0'`,
        [family_id, status]
      );
    
      return rows;
    }
    static async getManagers(family_id) {
          const [rows] = await db.query(
            `SELECT 
                fm.user_id,
                fm.role,
                fm.status,
                u.name,
                u.avatar_url
             FROM family_members fm
             JOIN users u ON u.id = fm.user_id
             WHERE fm.family_id = ?
             AND fm.role IN ('owner','manager')
             AND fm.status = 'approved' AND fm.is_deleted = '0'`,
            [family_id]
          );
        
          return rows;
        }
    static async getMemberRole(family_id, user_id) {
      const [rows] = await db.query(
        `SELECT role FROM family_members 
         WHERE family_id = ? AND user_id = ? AND is_deleted = '0'`,
        [family_id, user_id]
      );
      return rows[0];
    }
    static async updateMemberRole(family_id, user_id, role) {
      await db.query(
        `UPDATE family_members 
         SET role = ? 
         WHERE family_id = ? AND user_id = ?`,
        [role, family_id, user_id]
      );
    }
    static async removeFamilyMember(family_id, user_id) {
      await db.query(
        `UPDATE family_members SET is_deleted='1'
         WHERE family_id = ? AND user_id = ?`,
        [family_id, user_id]
      );
    }
}

export default Family;