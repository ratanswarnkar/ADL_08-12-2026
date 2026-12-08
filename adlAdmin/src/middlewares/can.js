export const can = (permissionKey, action = "view") => {
 
  return (req, res, next) => {

    if (!req.session.user) {
      return res.status(401).render("admin/pages/401", {
        pageTitle: "Unauthorized"
      });
    }

    // If user is ADMIN, allow all
    if (req.session.user.role === 'ADMIN') {
      return next();
    }else if(req.session.user.role === 'COIN_SELLER'){
        return next();
    }
    

    const permissions = req.permissions || {};

    if (!permissions[permissionKey]) {
        console.log('permissionKey',permissionKey)
      return res.status(403).render("admin/pages/403", {
        pageTitle: "Access Denied"
      });
    }
   
    if (!permissions[permissionKey][action]) {
        console.log('permissionKey second',permissionKey)
      return res.status(403).render("admin/pages/403", {
        pageTitle: "Access Denied"
      });
    }

    next();
  };
};
