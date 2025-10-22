import { getCache, setCache } from '@/config/redis';
import { logger } from '@/utils/logger';

export interface RateLimitConfig {
  maxRequests: number;
  windowSeconds: number;
  userType?: 'free' | 'logged-in' | 'premium';
}

export interface RateLimitResult {
  allowed: boolean;
  remaining: number;
  resetIn: number;
  limit: number;
}

export class RateLimitService {
  private readonly limits = {
    free: { maxRequests: 20, windowSeconds: 3600 },        // 20/hour for anonymous
    'logged-in': { maxRequests: 100, windowSeconds: 3600 }, // 100/hour for users
    premium: { maxRequests: 1000, windowSeconds: 3600 }     // 1000/hour for premium
  };

  /**
   * Check if user has exceeded rate limit
   */
  async checkRateLimit(
    identifier: string, 
    userType: 'free' | 'logged-in' | 'premium' = 'free'
  ): Promise<RateLimitResult> {
    const config = this.limits[userType];
    const key = `ratelimit:search:${identifier}`;

    try {
      // Get current count
      const currentCount = (await getCache(key)) || 0;
      const count = typeof currentCount === 'number' ? currentCount : parseInt(currentCount);

      // Check if limit exceeded
      if (count >= config.maxRequests) {
        const ttl = await this.getTTL(key);
        
        logger.warn(`Rate limit exceeded for ${identifier} (${userType})`);
        
        return {
          allowed: false,
          remaining: 0,
          resetIn: ttl > 0 ? ttl : config.windowSeconds,
          limit: config.maxRequests
        };
      }

      // Increment counter
      const newCount = count + 1;
      await setCache(key, newCount, config.windowSeconds);

      const ttl = await this.getTTL(key);

      return {
        allowed: true,
        remaining: config.maxRequests - newCount,
        resetIn: ttl,
        limit: config.maxRequests
      };

    } catch (error) {
      logger.error('Rate limit check failed:', error);
      // On error, allow the request (fail open)
      return {
        allowed: true,
        remaining: config.maxRequests,
        resetIn: config.windowSeconds,
        limit: config.maxRequests
      };
    }
  }

  /**
   * Get TTL for rate limit key
   */
  private async getTTL(key: string): Promise<number> {
    try {
      const ttl = await getCache(`${key}:ttl`);
      return ttl || 3600;
    } catch (error) {
      return 3600;
    }
  }

  /**
   * Reset rate limit for user (admin function)
   */
  async resetRateLimit(identifier: string): Promise<void> {
    const key = `ratelimit:search:${identifier}`;
    try {
      await setCache(key, 0, 1);
      logger.info(`✓ Rate limit reset for: ${identifier}`);
    } catch (error) {
      logger.error('Failed to reset rate limit:', error);
    }
  }

  /**
   * Get rate limit status
   */
  async getRateLimitStatus(
    identifier: string,
    userType: 'free' | 'logged-in' | 'premium' = 'free'
  ): Promise<RateLimitResult> {
    const config = this.limits[userType];
    const key = `ratelimit:search:${identifier}`;

    try {
      const currentCount = (await getCache(key)) || 0;
      const count = typeof currentCount === 'number' ? currentCount : parseInt(currentCount);
      const ttl = await this.getTTL(key);

      return {
        allowed: count < config.maxRequests,
        remaining: Math.max(0, config.maxRequests - count),
        resetIn: ttl,
        limit: config.maxRequests
      };
    } catch (error) {
      return {
        allowed: true,
        remaining: config.maxRequests,
        resetIn: config.windowSeconds,
        limit: config.maxRequests
      };
    }
  }
}

export const rateLimitService = new RateLimitService();

