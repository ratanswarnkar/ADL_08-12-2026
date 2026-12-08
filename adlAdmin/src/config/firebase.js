import { initializeApp, cert } from "firebase-admin/app";
import { getMessaging } from "firebase-admin/messaging";
import dotenv from "dotenv";
import fs from "fs";

dotenv.config();

let messaging = null;

try {
  const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
  const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

  if (!serviceAccountPath && !serviceAccountJson) {
    throw new Error(
      "Missing FIREBASE_SERVICE_ACCOUNT_PATH or FIREBASE_SERVICE_ACCOUNT_JSON in environment"
    );
  }

  const serviceAccount = serviceAccountJson
    ? JSON.parse(serviceAccountJson.replace(/\\n/g, "\n"))
    : JSON.parse(fs.readFileSync(serviceAccountPath, "utf8"));

  const app = initializeApp({
    credential: cert(serviceAccount),
  });

  messaging = getMessaging(app);

  console.log("✅ Firebase Admin initialized");
} catch (error) {
  console.error("⚠️ Firebase Admin initialization failed:", error);
}

export { messaging };