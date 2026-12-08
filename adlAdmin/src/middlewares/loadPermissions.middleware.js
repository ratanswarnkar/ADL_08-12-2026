import PermissionModel from "../models/permission.model.js";

const loadPermissions = async (req, res, next) => {

  try {

    if (!req.session.user) {
      req.permissions = {};
      res.locals.permissions = {};
      return next();
    }

    const role = req.session.user.role;

    // If role is ADMIN, give all permissions
    if (role === 'ADMIN') {
      req.permissions = {}; // Will be handled in can middleware
      res.locals.permissions = {}; // Will be handled in can middleware
      return next();
    }

    const rows = await PermissionModel.getPermissionsByRole(role);
  
 

    const permissions = {};

    rows.forEach(row => {

      const module = row.key_name;

      permissions[module] = {
        view: row.can_view === 1,
        create: row.can_create === 1,
        update: row.can_update === 1,
        delete: row.can_delete === 1
      };

    });

    req.permissions = permissions;
    res.locals.permissions = permissions;
 

    next();

  } catch (error) {

    console.error("Permission middleware error:", error);

    req.permissions = {};
    res.locals.permissions = {};

    next();

  }

};

export default loadPermissions;