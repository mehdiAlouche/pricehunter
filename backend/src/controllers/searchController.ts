import { Request, Response } from 'express';
import { db } from '@/config/database';
import { getCache, setCache } from '@/config/redis';
import { logger } from '@/utils/logger';
import { CustomError } from '@/middleware/errorHandler';
import { perplexityService } from '@/services/perplexityService';
import { geminiService } from '@/services/geminiService';
import { tavilyService } from '@/services/tavilyService';
import { mockLLMService } from '@/services/mockLLMService';
import { smartCacheService } from '@/services/smartCacheService';
import { rateLimitService } from '@/services/rateLimitService';

// Select LLM/Search provider based on environment
// Supports: tavily, perplexity, gemini, mock
const llmProvider = process.env['LLM_PROVIDER'] || 'tavily'; // Default to Tavily (FREE tier)

const getSearchService = () => {
  switch (llmProvider) {
    case 'perplexity': return perplexityService;
    case 'gemini': return geminiService;
    case 'tavily': return tavilyService;
    case 'mock': return mockLLMService;
    default: 
      logger.warn(`Unknown LLM_PROVIDER: ${llmProvider}, using Tavily`);
      return tavilyService;
  }
};

const llmService = getSearchService();

// Search products by text - LLM-POWERED PRICE SEARCH
export const searchByText = async (req: Request, res: Response): Promise<void> => {
  const startTime = Date.now();
  
  try {
    const { q, minPrice, maxPrice, stores, useCache = 'true' } = req.query;

    if (!q || typeof q !== 'string') {
      throw new CustomError('Search query is required', 400);
    }

    // Get user identifier (IP or user ID)
    const userId = (req as any).user?.id || req.ip || 'anonymous';
    const userType = (req as any).user?.premium ? 'premium' : (req as any).user ? 'logged-in' : 'free';

    // ============================================
    // RATE LIMITING - Prevent abuse
    // ============================================
    const rateLimitCheck = await rateLimitService.checkRateLimit(userId, userType);
    
    // Add rate limit headers
    res.setHeader('X-RateLimit-Limit', rateLimitCheck.limit);
    res.setHeader('X-RateLimit-Remaining', rateLimitCheck.remaining);
    res.setHeader('X-RateLimit-Reset', rateLimitCheck.resetIn);

    if (!rateLimitCheck.allowed) {
      res.status(429).json({
        success: false,
        error: 'Rate limit exceeded',
        message: `You have exceeded the limit of ${rateLimitCheck.limit} searches per hour.`,
        resetIn: rateLimitCheck.resetIn,
        upgrade: userType === 'free' ? 'Create an account for 100 searches/hour' : 'Upgrade to premium for unlimited searches'
      });
      return;
    }

    logger.info(`🔍 Search request: "${q}" (User: ${userId}, Type: ${userType}, Remaining: ${rateLimitCheck.remaining})`);

    // ============================================
    // SMART CACHING - Check all cache layers
    // ============================================
    if (useCache === 'true') {
      const cachedResult = await smartCacheService.getCachedSearch(q);
      
      if (cachedResult) {
        const totalTime = Date.now() - startTime;
        logger.info(`✓ Cache hit! Returned in ${totalTime}ms from ${cachedResult.cacheSource}`);
        
        res.status(200).json({
          success: true,
          data: cachedResult,
          cached: true,
          cacheSource: cachedResult.cacheSource,
          responseTime: totalTime
        });
        return;
      }
    }

    // ============================================
    // LLM API CALL - Only 3-5% of requests reach here!
    // ============================================
    logger.info(`→ ${llmProvider.toUpperCase()} API call for: "${q}"`);
    
    const searchResults = await llmService.searchPrices(q);

    // Apply filters if provided
    let filteredProducts = searchResults.products;

    if (minPrice) {
      const min = parseFloat(minPrice as string);
      filteredProducts = filteredProducts.filter(p => p.price >= min);
    }

    if (maxPrice) {
      const max = parseFloat(maxPrice as string);
      filteredProducts = filteredProducts.filter(p => p.price <= max);
    }

    if (stores && typeof stores === 'string') {
      const storeList = stores.split(',').map(s => s.trim().toLowerCase());
      filteredProducts = filteredProducts.filter(p => 
        storeList.includes(p.store.toLowerCase())
      );
    }

    // Recalculate best price if filtered
    const bestPrice = filteredProducts.length > 0 
      ? searchResults.bestPrice
      : undefined;

    const result = {
      query: searchResults.query,
      totalResults: filteredProducts.length,
      products: filteredProducts,
      bestPrice,
      searchTime: searchResults.searchTime,
      stores: searchResults.stores,
      scrapedAt: searchResults.scrapedAt
    };

    // ============================================
    // SAVE TO ALL CACHE LAYERS
    // ============================================
    await smartCacheService.saveToCache(q, result, {
      redisTTL: 3600,   // 1 hour
      dbTTL: 86400      // 24 hours
    });

    // ============================================
    // TRACK API USAGE (for cost monitoring)
    // ============================================
    try {
      await db('api_usage').insert({
        user_id: (req as any).user?.id,
        query: q,
        service: llmProvider,
        cost: llmProvider === 'gemini' ? 0 : 0.005, // Gemini is FREE!
        results_count: result.totalResults,
        response_time_ms: Date.now() - startTime,
        created_at: new Date()
      });
    } catch (dbError) {
      logger.warn('Could not track API usage:', dbError);
    }

    // ============================================
    // LOG SEARCH HISTORY (for analytics)
    // ============================================
    try {
      await db('search_history').insert({
        user_id: (req as any).user?.id,
        search_query: q,
        results_count: result.totalResults,
        search_time_ms: result.searchTime,
        stores_searched: result.stores,
        searched_at: new Date(),
        ip_address: req.ip,
        user_agent: req.get('user-agent')
      });
    } catch (dbError) {
      logger.warn('Could not log search history:', dbError);
    }

    const totalTime = Date.now() - startTime;

    res.status(200).json({
      success: true,
      data: result,
      cached: false,
      responseTime: totalTime
    });

  } catch (error) {
    logger.error('Error in LLM price search:', error);
    throw error;
  }
};

// Search products by image
export const searchByImage = async (req: Request, res: Response): Promise<void> => {
  try {
    const { image, category: _category, brand: _brand, page = 1, limit = 20 } = req.body;

    if (!image) {
      throw new CustomError('Image is required', 400);
    }

    // TODO: Implement image recognition/similarity search
    // For now, return a placeholder response
    // This would typically involve:
    // 1. Processing the image with a vision API (Google Vision, AWS Rekognition, etc.)
    // 2. Extracting product features or text
    // 3. Searching for similar products in the database

    logger.info('Image search requested - feature not fully implemented');

    res.status(200).json({
      success: true,
      data: {
        products: [],
        pagination: {
          page: parseInt(page as string),
          limit: parseInt(limit as string),
          total: 0,
          pages: 0
        },
        message: 'Image search feature is under development'
      }
    });
  } catch (error) {
    logger.error('Error searching by image:', error);
    throw error;
  }
};

// Get search suggestions
export const getSearchSuggestions = async (req: Request, res: Response): Promise<void> => {
  try {
    const { q, limit = 10 } = req.query;

    if (!q || typeof q !== 'string') {
      res.status(200).json({
        success: true,
        data: []
      });
      return;
    }

    // Try to get from cache
    const cacheKey = `suggestions:${q}:${limit}`;
    const cachedSuggestions = await getCache(cacheKey);

    if (cachedSuggestions) {
      res.status(200).json({
        success: true,
        data: cachedSuggestions,
        cached: true
      });
      return;
    }

    // Get product name suggestions
    const productSuggestions = await db('products')
      .select('name', 'brand', 'category')
      .where('name', 'ilike', `%${q}%`)
      .orWhere('brand', 'ilike', `%${q}%`)
      .groupBy('name', 'brand', 'category')
      .limit(parseInt(limit as string));

    // Get brand suggestions
    const brandSuggestions = await db('products')
      .select('brand')
      .where('brand', 'ilike', `%${q}%`)
      .groupBy('brand')
      .limit(5);

    // Get category suggestions
    const categorySuggestions = await db('products')
      .select('category')
      .where('category', 'ilike', `%${q}%`)
      .groupBy('category')
      .limit(5);

    const suggestions = {
      products: productSuggestions,
      brands: brandSuggestions.map(b => b.brand),
      categories: categorySuggestions.map(c => c.category)
    };

    // Cache suggestions for 1 hour
    await setCache(cacheKey, suggestions, 3600);

    res.status(200).json({
      success: true,
      data: suggestions
    });
  } catch (error) {
    logger.error('Error getting search suggestions:', error);
    throw error;
  }
};

