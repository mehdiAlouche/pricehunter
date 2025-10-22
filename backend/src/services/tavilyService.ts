import axios from 'axios';
import { logger } from '@/utils/logger';
import { SearchResult, PriceResult } from './perplexityService';

/**
 * Tavily AI Search Service
 * Real-time web search with structured responses
 * FREE TIER: 1,000 searches/month
 * Perfect for development and MVP!
 */
export class TavilySearchService {
  private apiKey: string;
  private baseUrl = 'https://api.tavily.com/search';

  constructor() {
    this.apiKey = process.env['TAVILY_API_KEY'] || '';
    
    if (!this.apiKey) {
      logger.warn('TAVILY_API_KEY not found in environment variables');
    }
  }

  /**
   * Search for product prices using Tavily web search
   */
  async searchPrices(query: string): Promise<SearchResult> {
    const startTime = Date.now();
    
    try {
      if (!this.apiKey) {
        throw new Error('Tavily API key not configured');
      }

      logger.info(`🔍 Tavily API: Searching for "${query}"`);

      // Build search query for Moroccan stores
      const searchQuery = `${query} price Morocco Jumia Marjane Electroplanet site:jumia.ma OR site:marjanemall.ma OR site:electroplanet.ma`;

      const response = await axios.post(
        this.baseUrl,
        {
          api_key: this.apiKey,
          query: searchQuery,
          search_depth: 'advanced',
          max_results: 10,
          include_answer: true,
          include_raw_content: false,
          include_images: true  // ✅ Enable images!
        },
        {
          headers: {
            'Content-Type': 'application/json'
          },
          timeout: 30000
        }
      );

      const answer = response.data.answer || '';
      const results = response.data.results || [];

      logger.info(`Tavily returned ${results.length} search results`);

      // Extract images from Tavily response
      const images = response.data.images || [];
      logger.info(`Tavily returned ${images.length} images`);

      if (images.length === 0) {
        logger.warn('⚠️ No images returned by Tavily - products will have no images');
      } else {
        logger.info(`✅ Main product image available: ${images[0]}`);
      }

      // Extract prices from search results and answer
      const products = this.extractPricesFromResults(query, answer, results, images);

      if (products.length === 0) {
        logger.warn(`No products found by Tavily for: ${query}`);
      }

      // Calculate best price
      const bestPrice = this.findBestPrice(products);

      // Get unique stores
      const stores = [...new Set(products.map(p => p.store))];

      const searchTime = Date.now() - startTime;

      logger.info(`✓ Tavily found ${products.length} products from ${stores.length} stores in ${searchTime}ms`);

      return {
        query,
        totalResults: products.length,
        products: this.sortByPrice(products),
        bestPrice,
        searchTime,
        stores,
        scrapedAt: new Date().toISOString()
      };

    } catch (error: any) {
      const searchTime = Date.now() - startTime;
      logger.error(`✗ Tavily API error: ${error.message}`);
      
      if (error.response?.status === 401) {
        logger.error('Invalid Tavily API key');
      } else if (error.response?.status === 429) {
        logger.error('Tavily API rate limit exceeded');
      } else if (error.response?.data) {
        logger.error('Tavily error details:', error.response.data);
      }

      return this.emptyResult(query, searchTime);
    }
  }

  /**
   * Extract price information from Tavily results
   */
  private extractPricesFromResults(_query: string, _answer: string, results: any[], images: string[] = []): PriceResult[] {
    const products: PriceResult[] = [];
    
    // Use the first image as the main product image (all products will share this)
    const mainProductImage = images.length > 0 ? images[0] : undefined;
    
    // Process each search result
    for (let i = 0; i < results.length; i++) {
      const result = results[i];
      const url = result.url || '';
      const content = result.content || '';
      const title = result.title || '';
      
      // Try to find a specific image for this result, fallback to main product image
      const imageUrl = images[i] || mainProductImage;
      
      // Determine store from URL
      let store = 'Unknown';
      if (url.includes('jumia.ma')) store = 'Jumia';
      else if (url.includes('marjanemall.ma')) store = 'Marjane';
      else if (url.includes('electroplanet.ma')) store = 'Electroplanet';
      else if (url.includes('amazon.')) store = 'Amazon';
      else if (url.includes('aliexpress.')) store = 'AliExpress';
      else continue; // Skip unknown stores
      
      // Extract ALL price mentions from content
      const pricePatterns = [
        /(\d{1,3}(?:[,\s]\d{3})*(?:[.,]\d{2})?)\s*(?:MAD|DH|Dhs?|Dirhams?)/gi,
        /(?:Price|Prix|سعر)[\s:]*(\d{1,3}(?:[,\s]\d{3})*(?:[.,]\d{2})?)\s*(?:MAD|DH)?/gi,
        /(\d{1,3}(?:[,\s]\d{3})*(?:[.,]\d{2})?)\s*(?:DH|MAD)/gi
      ];
      
      let foundPrice = false;
      
      for (const pattern of pricePatterns) {
        const priceMatches = content.matchAll(pattern);
        for (const match of priceMatches) {
          const priceText = match[1] || match[0];
          const price = this.extractPrice(priceText);
          
          // Valid price range for electronics in Morocco
          if (price >= 50 && price <= 100000 && title) {
            const product: PriceResult = {
              name: this.cleanProductName(title),
              price,
              currency: 'MAD',
              store,
              url: url || '',
              availability: true
            };
            
            // Only add imageUrl if it exists
            if (imageUrl) {
              product.imageUrl = imageUrl;
            }
            
            products.push(product);
            foundPrice = true;
            break; // Take first valid price for this result
          }
        }
        if (foundPrice) break;
      }
    }
    
    // Remove duplicates and limit
    const unique = this.removeDuplicates(products);
    
    logger.info(`Extracted ${unique.length} products from Tavily results`);
    
    return unique.slice(0, 10);
  }

  /**
   * Clean product name
   */
  private cleanProductName(name: string): string {
    // Remove common noise from titles
    return name
      .replace(/\s*-\s*Jumia.*$/i, '')
      .replace(/\s*-\s*Marjane.*$/i, '')
      .replace(/\s*-\s*Electroplanet.*$/i, '')
      .replace(/\s*\|.*$/,'')
      .trim()
      .substring(0, 150);
  }


  /**
   * Remove duplicate products
   */
  private removeDuplicates(products: PriceResult[]): PriceResult[] {
    const seen = new Map<string, PriceResult>();
    
    for (const product of products) {
      const key = `${product.store}-${product.price}`;
      if (!seen.has(key)) {
        seen.set(key, product);
      }
    }
    
    return Array.from(seen.values());
  }

  /**
   * Extract numeric price from text
   */
  private extractPrice(priceText: string): number {
    const cleaned = priceText.replace(/[^\d.,]/g, '');
    const normalized = cleaned.replace(',', '.');
    return parseFloat(normalized) || 0;
  }

  /**
   * Find best price
   */
  private findBestPrice(products: PriceResult[]): SearchResult['bestPrice'] {
    if (products.length === 0) return undefined;

    const bestProduct = products.reduce((min, p) => p.price < min.price ? p : min);
    const avgPrice = products.reduce((sum, p) => sum + p.price, 0) / products.length;
    const savings = avgPrice - bestProduct.price;
    const savingsPercentage = (savings / avgPrice) * 100;

    return {
      product: bestProduct,
      savings: Math.round(savings * 100) / 100,
      savingsPercentage: Math.round(savingsPercentage * 100) / 100
    };
  }

  /**
   * Sort products by price
   */
  private sortByPrice(products: PriceResult[]): PriceResult[] {
    return products.sort((a, b) => a.price - b.price);
  }

  /**
   * Return empty result
   */
  private emptyResult(query: string, searchTime: number): SearchResult {
    return {
      query,
      totalResults: 0,
      products: [],
      bestPrice: undefined,
      searchTime,
      stores: [],
      scrapedAt: new Date().toISOString()
    };
  }
}

export const tavilyService = new TavilySearchService();

