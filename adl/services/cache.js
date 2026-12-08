// services/cache.js - Abstraction layer for caching
// Works without Redis now, easy to add Redis later
import Redis from "ioredis";

class CacheService {
  constructor() {
    // Set REDIS_ENABLED=true in .env to use Redis
    this.useRedis = process.env.REDIS_ENABLED === 'true';

    if (this.useRedis) {
      // Redis implementation
      this.redis = new Redis(process.env.REDIS_URL || "redis://localhost:6379");
      console.log("✅ Using Redis for caching");
    } else {
      // In-memory cache (current implementation)
      this.cache = new Map();
      this.timers = new Map(); // For TTL cleanup
      console.log("✅ Using in-memory cache (Redis-free)");
    }
  }

  // Get value from cache
  async get(key) {
    if (this.useRedis) {
      const value = await this.redis.get(key);
      return value ? JSON.parse(value) : null;
    } else {
      return this.cache.get(key) || null;
    }
  }

  // Set value in cache with TTL (time to live in seconds)
  async set(key, value, ttl = 300) {
    if (this.useRedis) {
      await this.redis.setex(key, ttl, JSON.stringify(value));
    } else {
      this.cache.set(key, value);

      // Clear existing timer if any
      if (this.timers.has(key)) {
        clearTimeout(this.timers.get(key));
      }

      // Set TTL timer
      const timer = setTimeout(() => {
        this.cache.delete(key);
        this.timers.delete(key);
      }, ttl * 1000);

      this.timers.set(key, timer);
    }
  }

  // Delete value from cache
  async del(key) {
    if (this.useRedis) {
      await this.redis.del(key);
    } else {
      this.cache.delete(key);
      if (this.timers.has(key)) {
        clearTimeout(this.timers.get(key));
        this.timers.delete(key);
      }
    }
  }

  // Increment value (for unread counts)
  async incr(key) {
    if (this.useRedis) {
      return await this.redis.incr(key);
    } else {
      const current = this.cache.get(key) || 0;
      const newValue = parseInt(current) + 1;
      this.cache.set(key, newValue);
      return newValue;
    }
  }

  // Decrement value
  async decr(key) {
    if (this.useRedis) {
      return await this.redis.decr(key);
    } else {
      const current = this.cache.get(key) || 0;
      const newValue = Math.max(0, parseInt(current) - 1);
      this.cache.set(key, newValue);
      return newValue;
    }
  }

  // Add to set (for tracking user conversations)
  async sadd(key, member) {
    if (this.useRedis) {
      return await this.redis.sadd(key, member);
    } else {
      if (!this.cache.has(key)) {
        this.cache.set(key, new Set());
      }
      this.cache.get(key).add(member);
      return 1;
    }
  }

  // Remove from set
  async srem(key, member) {
    if (this.useRedis) {
      return await this.redis.srem(key, member);
    } else {
      if (this.cache.has(key)) {
        this.cache.get(key).delete(member);
      }
      return 1;
    }
  }

  // Get all members of set
  async smembers(key) {
    if (this.useRedis) {
      return await this.redis.smembers(key);
    } else {
      const set = this.cache.get(key);
      return set ? Array.from(set) : [];
    }
  }

  // Clear all cache (useful for testing)
  async flushAll() {
    if (this.useRedis) {
      await this.redis.flushall();
    } else {
      this.cache.clear();
      this.timers.forEach(timer => clearTimeout(timer));
      this.timers.clear();
    }
  }
}

// Export singleton instance
const cacheService = new CacheService();
export { cacheService as default };
