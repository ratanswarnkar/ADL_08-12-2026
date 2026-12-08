// WhatsApp OTP provider registry.
//
// Provider interface:
//   name: string
//   ready(): boolean                         all required config present
//   managesOtp: boolean                      true -> provider generates/verifies codes
//   sendOtp({ to, code, ttlSeconds, message }) (managesOtp=false) deliver our code;
//                                            throws ProviderError (see pchatProvider.js)
//   startVerification({ to }) -> ref         (managesOtp=true)
//   checkVerification({ to, code, ref }) -> boolean
//
// To add the purchased provider: create providers/<name>.js implementing the
// interface from its API documentation, register it below, then set
// WHATSAPP_PROVIDER=<name> (legacy alias WHATSAPP_OTP_PROVIDER) and WHATSAPP_OTP_ENABLED=true.
import mockProvider from "./mockProvider.js";
import pchatProvider from "./pchatProvider.js";

const disabledProvider = {
  name: "disabled",
  managesOtp: false,
  ready: () => false,
  async sendOtp() {
    throw new Error("WhatsApp OTP provider is disabled");
  }
};

const registry = {
  disabled: disabledProvider,
  mock: mockProvider,
  pchat: pchatProvider
};

export function getProvider() {
  const key = String(process.env.WHATSAPP_PROVIDER || process.env.WHATSAPP_OTP_PROVIDER || "disabled").toLowerCase();
  return registry[key] || disabledProvider;
}
