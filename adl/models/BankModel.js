import db from "../config/db.js";

class BankModel {

    // Add Bank/UPI Account
    static async addBankAccount(data) {

        const sql = `
            INSERT INTO user_bank_accounts
            (
                user_id,
                account_type,
                account_holder_name,
                bank_name,
                account_number,
                ifsc_code,
                branch_name,
                upi_id
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        `;

        const [result] = await db.query(sql, [
            data.user_id,
            data.account_type,
            data.account_holder_name,
            data.bank_name,
            data.account_number,
            data.ifsc_code,
            data.branch_name,
            data.upi_id
        ]);

        return result.insertId;
    }

    // Get User Accounts
    static async getAccounts(userId) {

        const sql = `
            SELECT *
            FROM user_bank_accounts
            WHERE user_id = ?
            AND status = 1 AND is_deleted=0
            ORDER BY is_default DESC, id DESC
        `;

        const [rows] = await db.query(sql, [userId]);

        return rows;
    }

    // Delete Account
    static async deleteAccount(accountId, userId) {
        const sql = `UPDATE user_bank_accounts SET is_deleted='1' WHERE id= ? AND user_id= ?`;
        const [result] = await db.query(sql, [accountId, userId]);
        return result.affectedRows;
    }

}

export default BankModel;