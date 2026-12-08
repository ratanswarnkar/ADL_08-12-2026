// Local development provider: sends nothing. The generated code is printed to
// the server console ONLY when WHATSAPP_OTP_MOCK_LOG_CODE=true and NODE_ENV is
// not "production", so the flow can be tested on a LAN phone without a real
// WhatsApp message. It refuses to run in production.
export default {
  name: "mock",
  managesOtp: false,
  ready() {
    return process.env.NODE_ENV !== "production";
  },
  async sendOtp({ to, code }) {
    if (process.env.NODE_ENV === "production") {
      throw new Error("Mock WhatsApp OTP provider cannot run in production");
    }
    const masked = `${to.slice(0, 3)}******${to.slice(-2)}`;
    if (String(process.env.WHATSAPP_OTP_MOCK_LOG_CODE).toLowerCase() === "true") {
      console.log(`[WhatsApp OTP MOCK] code for ${masked}: ${code} (not sent)`);
    } else {
      console.log(`[WhatsApp OTP MOCK] code generated for ${masked} (not sent, not logged)`);
    }
  }
};
