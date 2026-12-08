import pool from "../config/db.js";

const PermissionModel = {

  async getPermissionsByRole(role) {

    const [rows] = await pool.query(`
      SELECT 
        p.key_name,
        COALESCE(rp.can_view,0)   AS can_view,
        COALESCE(rp.can_create,0) AS can_create,
        COALESCE(rp.can_update,0) AS can_update,
        COALESCE(rp.can_delete,0) AS can_delete
      FROM permissions p
      LEFT JOIN role_permissions rp
        ON rp.permission_id = p.id
       AND rp.role = ?
      WHERE p.status = 1
    `, [role]);

    return rows;

  },


  async getAllPermissionsWithRoles() {

    const [rows] = await pool.query(`
      SELECT 
        p.id,
        p.key_name,
        p.description,
        COALESCE(rp.role,'AGENT') as role,
        COALESCE(rp.can_view,0)   AS can_view,
        COALESCE(rp.can_create,0) AS can_create,
        COALESCE(rp.can_update,0) AS can_update,
        COALESCE(rp.can_delete,0) AS can_delete
      FROM permissions p
      LEFT JOIN role_permissions rp
        ON rp.permission_id = p.id
      WHERE p.status = 1
      ORDER BY p.key_name, rp.role
    `);

    return rows;

  },


 async updatePermission(key, role, perms) {

  console.log(key, role, perms);

  // 1️⃣ Get permission id
  const [permRows] = await pool.query(
    "SELECT id FROM permissions WHERE key_name = ?",
    [key]
  );

  if (!permRows.length) {
    console.log("Permission not found:", key);
    return;
  }

  const permissionId = permRows[0].id;

  // 2️⃣ Check if role_permission exists
  const [rows] = await pool.query(
    `SELECT id FROM role_permissions 
     WHERE permission_id = ? AND role = ?`,
    [permissionId, role]
  );

  if (rows.length) {

    // 3️⃣ UPDATE
    await pool.query(
      `UPDATE role_permissions
       SET 
        can_view=?,
        can_create=?,
        can_update=?,
        can_delete=?
       WHERE permission_id=? AND role=?`,
      [
        perms.view ? 1 : 0,
        perms.create ? 1 : 0,
        perms.update ? 1 : 0,
        perms.delete ? 1 : 0,
        permissionId,
        role
      ]
    );

  } else {

    // 4️⃣ INSERT
    await pool.query(
      `INSERT INTO role_permissions
      (permission_id, role, can_view, can_create, can_update, can_delete)
      VALUES (?, ?, ?, ?, ?, ?)`,
      [
        permissionId,
        role,
        perms.view ? 1 : 0,
        perms.create ? 1 : 0,
        perms.update ? 1 : 0,
        perms.delete ? 1 : 0
      ]
    );

  }

},
 async getRolePermissionList() {

  const [rows] = await pool.query(`
    SELECT 
      r.role_name,
      pr.id AS permission_id,
      p.key_name AS module,
      pr.can_view,
      pr.can_create,
      pr.can_update,
      pr.can_delete
    FROM roles r
    LEFT JOIN role_permissions pr 
      ON r.role_name = pr.role
    LEFT JOIN permissions p
      ON pr.permission_id = p.id
    ORDER BY r.role_name
  `);

  return rows;

},
 async getAllModules() {

    const [rows] = await pool.query(`
      SELECT id, key_name, description
      FROM permissions
      ORDER BY key_name
    `);

    return rows;

  },
  async getRolePermissions(role) {

    const [rows] = await pool.query(`
      SELECT 
        rp.permission_id,
        rp.can_view,
        rp.can_create,
        rp.can_update,
        rp.can_delete
      FROM role_permissions rp
      WHERE rp.role = ?
    `,[role]);

    return rows;

  },
  async updateRolePermission(role, permissionId, data) {
    await pool.query(`
      UPDATE role_permissions
      SET
        can_view = ?,
        can_create = ?,
        can_update = ?,
        can_delete = ?
      WHERE role = ? AND permission_id = ?
    `,[
      data.view ? 1 : 0,
      data.create ? 1 : 0,
      data.update ? 1 : 0,
      data.delete ? 1 : 0,
      role,
      permissionId
    ]);

  }

  


};

export default PermissionModel;