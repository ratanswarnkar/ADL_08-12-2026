// src/middlewares/auth.middleware.js
const adminAuth = (req, res, next) => {
  const user = req.session.user;

  // Not logged in
  if (!user) {
    return res.redirect("/admin/login");
  }

  // Only ADMIN & AGENT allowed
//   if (!["ADMIN", "AGENT"].includes(user.role)) {
//     return res.status(403).render("admin/pages/403", {
//       pageTitle: "Access Denied"
//     });
//   }

  next();
};

export default adminAuth;