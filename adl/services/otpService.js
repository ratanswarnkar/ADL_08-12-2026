import axios from "axios";
import db from "../config/db.js";
export const sendOtpService = async (mobile) => {
  try {
    // const url = `https://otp.fctechteam.org/send_otp.php?mode=live&digit=4&mobile=${mobile}`;
     const url =`https://indopay.cloud/otp/newsend_otp.php?merchant_key=0f83d0f9712bdfec4cd142b8584106e040bb622cbb1f292d&mobile_no=${mobile}&digit=4`;
    const response = await axios.get(url);

    return {
      success: true,
      data: response.data
    };
  } catch (err) {
    return {
      success: false,
      error: err.message
    };
  }
};
// export const verifyOtpService = async (mobile, otp) => {
//   try {
//     const url = `https://otp.fctechteam.org/verifyotp.php?mobile=${mobile}&otp=${otp}`;
//     const response = await axios.get(url);

//     return { success: true, data: response.data };
//   } catch (err) {
//     return { success: false, error: err.message };
//   }
// };

export const verifyOtpService = async (mobile, otp) => {
  try {
    // 🔹 Get OTP record
    const [rows] = await db.query(
      `SELECT * FROM user_otps WHERE mobile = ?`,
      [mobile]
    );

    // ❌ Mobile not found
    if (rows.length === 0) {
      return {
        success: false,
        errorCode: 400,
        message: "OTP not found"
      };
    }

    const record = rows[0];

    // ❌ OTP mismatch
    if (record.otp != otp) {
      return {
        success: false,
        errorCode: 400,
        message: "Invalid OTP"
      };
    }

    // ❌ OTP expired
    const now = new Date();
    if (record.expires_at < now) {
      return {
        success: false,
        errorCode: 400,
        message: "OTP expired"
      };
    }

    // ✅ SUCCESS → Reset otp_count + optional delete
    await db.query(
      `UPDATE user_otps 
       SET otp_count = 0 
       WHERE mobile = ?`,
      [mobile]
    );

    // 👉 (Optional but recommended)
    // delete OTP after success
    await db.query(
      `DELETE FROM user_otps WHERE mobile = ?`,
      [mobile]
    );

    return {
      success: true,
      data: {
        verified: true
      }
    };

  } catch (error) {
    return {
      success: false,
      errorCode: 500,
      message: error.message
    };
  }
};
