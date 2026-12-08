import pool from "../../config/db.js";

const SETTINGS_TABLE_SQL = `
  CREATE TABLE IF NOT EXISTS admin_settings (
    setting_key VARCHAR(100) PRIMARY KEY,
    setting_value VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  )
`;

async function ensureSettingsTable() {
  await pool.query(SETTINGS_TABLE_SQL);
}

async function getSetting(key, defaultValue = "") {
  await ensureSettingsTable();

  const [rows] = await pool.query(
    "SELECT setting_value FROM admin_settings WHERE setting_key = ?",
    [key]
  );

  return rows[0] ? rows[0].setting_value : defaultValue;
}

async function setSetting(key, value) {
  await ensureSettingsTable();

  await pool.query(
    `INSERT INTO admin_settings (setting_key, setting_value)
     VALUES (?, ?)
     ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value), updated_at = CURRENT_TIMESTAMP`,
    [key, String(value)]
  );
}

export const settingsPage = async (req, res) => {
  try {
    res.locals.activePage = "settings";

    const [charismaRatio, minimumWithdrawalAmount, superbeansRate] = await Promise.all([
      getSetting("charisma_ratio", "10"),
      getSetting("minimum_withdrawal_amount", "0"),
      getSetting("superbeans_rate", "1000")
    ]);

    res.render("admin/pages/settings", {
      pageTitle: "Settings",
      settings: {
        charisma_ratio: charismaRatio,
        minimum_withdrawal_amount: minimumWithdrawalAmount,
        superbeans_rate: superbeansRate
      }
    });
  } catch (err) {
    console.error("❌ settings page error:", err);
    res.render("admin/pages/settings", {
      pageTitle: "Settings",
      settings: {
        commission_percent: "0",
        minimum_withdrawal_amount: "0"
      }
    });
  }
};

export const updateSettings = async (req, res) => {
  try {
    res.locals.activePage = "settings";

    const charismaRatio = Number(req.body.charisma_ratio);
    const minimumWithdrawalAmount = Number(req.body.minimum_withdrawal_amount);
    const superbeansRate = Number(req.body.superbeans_rate);

    if (!Number.isFinite(charismaRatio) || !Number.isFinite(minimumWithdrawalAmount) || !Number.isFinite(superbeansRate)) {
      req.toast("error", "Please enter valid numeric values.");
      return res.redirect("/admin/settings");
    }

    if (charismaRatio <= 0 || minimumWithdrawalAmount < 0 || superbeansRate <= 0) {
      req.toast("error", "Charisma ratio and superbeans rate must be greater than 0, and withdrawal amount cannot be negative.");
      return res.redirect("/admin/settings");
    }

    await Promise.all([
      setSetting("charisma_ratio", charismaRatio.toFixed(2)),
      setSetting("minimum_withdrawal_amount", minimumWithdrawalAmount.toFixed(2)),
      setSetting("superbeans_rate", superbeansRate.toFixed(2))
    ]);

    req.toast("success", "Settings updated successfully.");
  } catch (err) {
    console.error("❌ update settings error:", err);
    req.toast("error", "Failed to update settings.");
  }

  res.redirect("/admin/settings");
};
