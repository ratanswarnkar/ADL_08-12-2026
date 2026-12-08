import dotenv from "dotenv";
import app from "./src/app.js";

dotenv.config();

const PORT = process.env.APP_PORT || 2033;

app.listen(PORT, () => {
  console.log(`✅ ADl server running at http://localhost:${PORT}`);
});
