// src/middlewares/guest.middleware.js
import { getPortalRedirectUrl } from '../utils/portalRouter.js';

const guestOnly = async (req, res, next) => {
  // prevent cached login page
  res.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, private");
  res.setHeader("Pragma", "no-cache");
  res.setHeader("Expires", "0");

  if (req.session.user) {
    // Redirect to appropriate dashboard based on role
    const portalUrl = await getPortalRedirectUrl(req.session.user.id, req.session.user.role);
    return res.redirect(portalUrl);
  }

  next();
};

export default guestOnly;