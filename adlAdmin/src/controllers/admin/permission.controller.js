import PermissionModel from "../../models/permission.model.js";
import pool from "../../config/db.js";

export const permissionsPage = async (req, res) => {
  const rows = await PermissionModel.getAllPermissionsWithRoles();
  const roles = ["ADMIN", "AGENT"];
  const grouped = {};
  rows.forEach(row => {

    if (!grouped[row.key_name]) {

      grouped[row.key_name] = {
        description: row.description || "",
        roles: {}
      };
      // initialize roles to avoid undefined errors
      roles.forEach(role => {
        grouped[row.key_name].roles[role] = {
          view: false,
          create: false,
          update: false,
          delete: false
        };
      });
    }
    if (row.role) {
      grouped[row.key_name].roles[row.role] = {
        view: row.can_view === 1,
        create: row.can_create === 1,
        update: row.can_update === 1,
        delete: row.can_delete === 1
      };
    }

  });
  res.render("admin/pages/permissions", {
    pageTitle: "Permission Management",
    activePage: "permissions",
    permissions: grouped,
    roles: roles
  });

};
export const updatePermissions = async (req, res) => {
 
//   try {
     const permissions = req.body.permissions || {};

    for (const permissionKey in permissions) {

      const roles = permissions[permissionKey];

      // split module + action
      const [module] = permissionKey.split(".");

      for (const role in roles) {

        if (role === "ADMIN") continue;

        const perms = roles[role] || {};

        await PermissionModel.updatePermission(
          module,   // pass module name only
          role,
          {
            view: perms.view === "on",
            create: perms.create === "on",
            update: perms.update === "on",
            delete: perms.delete === "on"
          }
        );

      }

    }
    req.toast("success", "Permissions updated successfully");
    res.redirect("/admin/permissions");

//   } catch (err) {

//     await conn.rollback();
//     console.error(err);

//     req.toast("error", "Permission update failed");
//     res.redirect("/admin/permissions");

//   } finally {
//     conn.release();
//   }
};
export const createRolePage = async (req, res) => {
  const modules = await PermissionModel.getAllModules();
  res.render("admin/pages/create-role", {
    modules
  });

};
export const createRole = async (req, res) => {
  const { role_name, permissions } = req.body;
  await pool.query(
    "INSERT INTO roles (role_name) VALUES (?)",
    [role_name]
  );
  if (permissions) {
    for (const key in permissions) {
      const perm = permissions[key];
      const permissionId = Number(perm.module_id);
      await pool.query(`
        INSERT INTO role_permissions
        (role, permission_id, can_view, can_create, can_update, can_delete)
        VALUES (?,?,?,?,?,?)
      `,[
        role_name,
        permissionId,
        perm.view ? 1 : 0,
        perm.create ? 1 : 0,
        perm.update ? 1 : 0,
        perm.delete ? 1 : 0
      ]);
    }
  }
  req.toast("success","Role created with permissions");
  res.redirect("/admin/role-permissions");
};
export const rolePermissionListPage = async (req, res) => {

  const rows = await PermissionModel.getRolePermissionList();

  const grouped = {};

  rows.forEach(row => {

    if (!grouped[row.role_name]) {
      grouped[row.role_name] = [];
    }

    grouped[row.role_name].push(row);

  });

  res.render("admin/pages/role-permission-list", {
    pageTitle: "Role Permission List",
    activePage: "role-permission-list",
    roles: grouped
  });

};
export const editRolePage = async (req, res) => {

  const role = req.params.role;

  const modules = await PermissionModel.getAllModules();

  const rows = await PermissionModel.getRolePermissions(role);

  const permissions = {};

  rows.forEach(r => {
    permissions[r.permission_id] = r;
  });

  res.render("admin/pages/edit-role", {
    role,
    modules,
    permissions
  });

};
export const updateRole = async (req, res) => {

  const { role_name, permissions } = req.body;

  for (const key in permissions) {

    const perm = permissions[key];

    await pool.query(`
      UPDATE role_permissions
      SET 
        can_view = ?,
        can_create = ?,
        can_update = ?,
        can_delete = ?
      WHERE role = ? AND permission_id = ?
    `,[
      perm.view ? 1 : 0,
      perm.create ? 1 : 0,
      perm.update ? 1 : 0,
      perm.delete ? 1 : 0,
      role_name,
      perm.module_id
    ]);

  }

  req.toast("success","Role permissions updated");

  res.redirect("/admin/role-permissions");

};
