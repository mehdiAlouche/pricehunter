import { db } from '@/config/database';
import { getCache, setCache } from '@/config/redis';
import { logger } from '@/utils/logger';

export interface CacheOptions {
  redisTTL?: number;      // Redis cache duration (seconds)
  dbTTL?: number;          // Database cache duration (seconds)
  skipCache?: boolean;     // Force fresh search
}

export class SmartCacheService {
  /**
   * Get cached search results (multi-layer)
   */
  async getCachedSearch(query: string): Promise<any | null> {
    const normalizedQuery = this.normalizeQuery(query);

    // Layer 1: Redis Cache (Fast - 1 hour default)
    try {
      const redisKey = `search:llm:${normalizedQuery}`;
      const redisCached = await getCache(redisKey);
      
      if (redisCached) {
        logger.info(`✓ Redis cache hit: ${query}`);
        await this.incrementCacheHit('redis');
        return { ...redisCached, cached: true, cacheSource: 'redis' };
      }
    } catch (error) {
      logger.warn('Redis cache check failed:', error);
    }

    // Layer 2: PostgreSQL Cache (Slower but longer - 24 hours)
    try {
      const dbCached = await db('search_cache')
        .where('search_query', normalizedQuery)
        .where('expires_at', '>', new Date())
        .orderBy('created_at', 'desc')
        .first();

      if (dbCached && dbCached.results) {
        logger.info(`✓ Database cache hit: ${query}`);
        
        // Promote to Redis for faster next access
        const redisKey = `search:llm:${normalizedQuery}`;
        await setCache(redisKey, dbCached.results, 3600);
        
        await this.incrementCacheHit('database');
        return { ...dbCached.results, cached: true, cacheSource: 'database' };
      }
    } catch (error) {
      logger.warn('Database cache check failed:', error);
    }

    return null;
  }

  /**
   * Save search results to all cache layers
   */
  async saveToCache(query: string, results: any, options: CacheOptions = {}): Promise<void> {
    const normalizedQuery = this.normalizeQuery(query);
    const redisTTL = options.redisTTL || 3600; // 1 hour default
    const dbTTL = options.dbTTL || 86400; // 24 hours default

    // Save to Redis (fast access)
    try {
      const redisKey = `search:llm:${normalizedQuery}`;
      await setCache(redisKey, results, redisTTL);
      logger.info(`✓ Saved to Redis cache: ${query} (TTL: ${redisTTL}s)`);
    } catch (error) {
      logger.error('Failed to save to Redis:', error);
    }

    // Save to PostgreSQL (longer term)
    try {
      await db('search_cache')
        .insert({
          search_query: normalizedQuery,
          filters: {},
          results: results,
          total_results: results.totalResults || 0,
          stores_searched: results.stores || [],
          created_at: new Date(),
          expires_at: new Date(Date.now() + dbTTL * 1000),
          hit_count: 0
        })
        .onConflict('search_query')
        .merge({
          results: results,
          total_results: results.totalResults || 0,
          stores_searched: results.stores || [],
          created_at: new Date(),
          expires_at: new Date(Date.now() + dbTTL * 1000)
        });
      
      logger.info(`✓ Saved to database cache: ${query} (TTL: ${dbTTL}s)`);
    } catch (error) {
      logger.error('Failed to save to database:', error);
    }
  }

  /**
   * Normalize query for consistent caching
   */
  private normalizeQuery(query: string): string {
    return query
      .toLowerCase()
      .trim()
      .replace(/\s+/g, ' ')
      .replace(/[^\w\s]/g, '');
  }

  /**
   * Increment cache hit statistics
   */
  private async incrementCacheHit(source: string): Promise<void> {
    try {
      const key = `stats:cache:${source}`;
      await setCache(key, ((await getCache(key)) || 0) + 1, 86400);
    } catch (error) {
      // Silently fail - stats are not critical
    }
  }

  /**
   * Get cache statistics
   */
  async getCacheStats(): Promise<any> {
    try {
      const redisHits = (await getCache('stats:cache:redis')) || 0;
      const dbHits = (await getCache('stats:cache:database')) || 0;
      const totalHits = redisHits + dbHits;

      // Get total API calls from database
      const apiCalls = await db('api_usage')
        .where('created_at', '>=', new Date(Date.now() - 24 * 3600 * 1000))
        .count('* as count')
        .first();

      const apiCount = parseInt(String(apiCalls?.['count'] || 0));
      const totalRequests = totalHits + apiCount;
      const cacheHitRate = totalRequests > 0 ? (totalHits / totalRequests) * 100 : 0;

      return {
        redis: {
          hits: redisHits,
          percentage: totalRequests > 0 ? (redisHits / totalRequests) * 100 : 0
        },
        database: {
          hits: dbHits,
          percentage: totalRequests > 0 ? (dbHits / totalRequests) * 100 : 0
        },
        totalCacheHits: totalHits,
        totalAPIcalls: apiCount,
        totalRequests,
        cacheHitRate: Math.round(cacheHitRate * 100) / 100
      };
    } catch (error) {
      logger.error('Failed to get cache stats:', error);
      return {};
    }
  }

  /**
   * Clear expired cache entries
   */
  async clearExpiredCache(): Promise<number> {
    try {
      const deleted = await db('search_cache')
        .where('expires_at', '<', new Date())
        .del();

      if (deleted > 0) {
        logger.info(`✓ Cleared ${deleted} expired cache entries`);
      }

      return deleted;
    } catch (error) {
      logger.error('Failed to clear expired cache:', error);
      return 0;
    }
  }
}

export const smartCacheService = new SmartCacheService();

