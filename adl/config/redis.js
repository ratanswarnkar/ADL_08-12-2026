import Redis from "ioredis";

/* LOCAL REDIS */
const redis = new Redis({
  host: "127.0.0.1",
  port: 6379,
  // password: "your_password", // if needed
});

/* EVENTS */
redis.on("connect", () => {
  console.log("🟢 Redis connected");
});

redis.on("error", (err) => {
  console.error("❌ Redis error", err);
});

export default redis;