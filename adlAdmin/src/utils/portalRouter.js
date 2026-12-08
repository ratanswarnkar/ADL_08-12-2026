import pool from "../config/db.js";

/**
 * Determine the appropriate portal URL based on user role and permissions
 */
export const getPortalRedirectUrl = async (userId, userRole) => {
  try {
    // For E-commerce role, always go to ecommerce panel
    if (userRole === 'E-commerce') {
      return "/ecommerce/dashboard";
    }

    // For AGENCY role, always go to agency panel
    if (userRole === 'COIN_SELLER') {
      return "/agency/dashboard";
    }

    // For AGENT role, always go to agency panel
    if (userRole === 'AGENT') {
      return "/agency/dashboard";
    }

    // For ADMIN role, check permissions to determine panel
    if (userRole === 'ADMIN') {
      // Get user permissions from database
      const [permRows] = await pool.query(
        `SELECT
          p.key_name
        FROM role_permissions rp
        JOIN roles r ON r.id = rp.role_id
        JOIN permissions p ON p.id = rp.permission_id
        JOIN admins a ON a.role = r.name
        WHERE a.id = ?`,
        [userId]
      );

      if (!permRows || permRows.length === 0) {
        return "/admin/dashboard";
      }

      // Extract permission keys
      const permissions = permRows.map(row => row.key_name);

      // If user has ONLY ecommerce permission, redirect to ecommerce panel
      if (permissions.length === 1 && permissions[0] === 'ecommerce') {
        return "/ecommerce/dashboard";
      }

      // If user has agency permissions, redirect to agency panel
      if (permissions.includes('agency')) {
        return "/agency/dashboard";
      }

      // Default admin panel for all other cases
      return "/admin/dashboard";
    }

    // Fallback for unknown roles
    return "/admin/dashboard";

  } catch (error) {
    console.error("Error determining portal redirect URL:", error);
    // Default fallback
    return "/admin/dashboard";
  }
};

/**
 * Portal mapping based on role and permissions
 * Extensible for future roles
 */
export const getPortalByRole = (role, permissions = {}) => {
  // E-commerce → ecommerce panel
  if (role === 'E-commerce') {
    return "/ecommerce/dashboard";
  }

  // AGENCY → agency panel
  if (role === 'AGENCY') {
    return "/agency/dashboard";
  }

  // AGENT → agency panel
  if (role === 'AGENT') {
    return "/agency/dashboard";
  }

  // ADMIN with only ecommerce permission → ecommerce panel
  if (role === 'ADMIN' && Object.keys(permissions).length === 1 && permissions['ecommerce']) {
    return "/ecommerce/dashboard";
  }

  // ADMIN with agency permissions → agency panel
  if (role === 'ADMIN' && permissions['agency']) {
    return "/agency/dashboard";
  }

  // ADMIN with multiple permissions or default → admin panel
  if (role === 'ADMIN') {
    return "/admin/dashboard";
  }

  // Fallback
  return "/admin/dashboard";
};
