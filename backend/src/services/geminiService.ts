import axios from 'axios';
import { logger } from '@/utils/logger';
import { SearchResult, PriceResult } from './perplexityService';

/**
 * Google Gemini Price Search Service
 * Uses Gemini 1.5 with Google Search grounding
 * FREE TIER: 60 requests/minute - Perfect for development!
 */
export class GeminiPriceSearchService {
  private apiKey: string;
  private model = 'gemini-2.5-flash'; // Latest Gemini model

  constructor() {
    this.apiKey = process.env['GEMINI_API_KEY'] || '';
    
    if (!this.apiKey) {
      logger.warn('GEMINI_API_KEY not found in environment variables');
    }
  }

  /**
   * Search for product prices using Gemini with Google Search
   */
  async searchPrices(query: string): Promise<SearchResult> {
    const startTime = Date.now();
    
    try {
      if (!this.apiKey) {
        throw new Error('Gemini API key not configured');
      }

      logger.info(`🤖 Gemini API: Searching for "${query}"`);

      const prompt = this.buildSearchPrompt(query);
      
      const url = `https://generativelanguage.googleapis.com/v1beta/models/${this.model}:generateContent?key=${this.apiKey}`;
      
      const response = await axios.post(
        url,
        {
          contents: [{
            parts: [{
              text: prompt
            }]
          }],
          generationConfig: {
            temperature: 0.2,
            topK: 40,
            topP: 0.95,
            maxOutputTokens: 2048,
          }
        },
        {
          headers: {
            'Content-Type': 'application/json'
          },
          timeout: 30000
        }
      );

      const textResponse = response.data.candidates?.[0]?.content?.parts?.[0]?.text || '';

      if (!textResponse) {
        logger.warn('Empty response from Gemini');
        return this.emptyResult(query, Date.now() - startTime);
      }

      // Extract products from response
      const products = this.extractProductsFromResponse(textResponse);

      if (products.length === 0) {
        logger.warn(`No products found by Gemini for: ${query}`);
      }

      // Calculate best price
      const bestPrice = this.findBestPrice(products);

      // Get unique stores
      const stores = [...new Set(products.map(p => p.store))];

      const searchTime = Date.now() - startTime;

      logger.info(`✓ Gemini found ${products.length} products from ${stores.length} stores in ${searchTime}ms`);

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
      logger.error(`✗ Gemini API error: ${error.message}`);
      
      if (error.response?.status === 401) {
        logger.error('Invalid Gemini API key');
      } else if (error.response?.status === 429) {
        logger.error('Gemini API rate limit exceeded');
      } else if (error.response?.data) {
        logger.error('Gemini error details:', error.response.data);
      }

      return this.emptyResult(query, searchTime);
    }
  }

  /**
   * Build search prompt for Gemini
   */
  private buildSearchPrompt(query: string): string {
    return `You are a price comparison assistant for Morocco. Search the web for current prices of "${query}" in Morocco.

Find prices from these Moroccan stores:
- Jumia.ma (largest online store in Morocco)
- Marjanemall.ma (Marjane supermarket)
- Electroplanet.ma (electronics store)
- Biougnach.ma
- Any other Moroccan e-commerce sites

Also check international stores that ship to Morocco:
- Amazon
- AliExpress

Return ONLY a valid JSON array (no markdown code blocks, no explanation) with this exact structure:

[
  {
    "name": "exact product name",
    "price": numeric_price_in_MAD,
    "currency": "MAD",
    "store": "store name",
    "url": "direct product URL",
    "availability": true
  }
]

IMPORTANT RULES:
1. Convert all prices to MAD (Moroccan Dirham):
   - 1 USD = 10 MAD
   - 1 EUR = 11 MAD
2. Price must be numeric only (e.g., 12999 not "12,999 MAD")
3. Include 8-15 results
4. Only include currently available products
5. Ensure URLs are valid and complete
6. Return ONLY the JSON array, nothing else

Search the web now and return the JSON array:`;
  }

  /**
   * Extract products from Gemini response
   */
  private extractProductsFromResponse(content: string): PriceResult[] {
    try {
      // Remove markdown code blocks if present
      let cleaned = content.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();
      
      // Try to find JSON array
      const jsonMatch = cleaned.match(/\[[\s\S]*\]/);
      
      if (!jsonMatch) {
        logger.warn('No JSON array found in Gemini response');
        logger.warn(`Response preview: ${content.substring(0, 300)}`);
        return [];
      }

      const products = JSON.parse(jsonMatch[0]);

      // Validate and clean products
      return products
        .filter((p: any) => p.name && p.price && p.store)
        .map((p: any) => ({
          name: String(p.name).trim(),
          price: parseFloat(p.price),
          currency: p.currency || 'MAD',
          store: String(p.store).trim(),
          url: String(p.url || '').trim(),
          availability: p.availability !== false,
          ...(p.originalPrice && { originalPrice: parseFloat(p.originalPrice) }),
          ...(p.discount && { discount: parseInt(p.discount) })
        }))
        .filter((p: PriceResult) => p.price > 0 && p.price < 1000000); // Sanity check

    } catch (error: any) {
      logger.error(`Error parsing Gemini response: ${error.message}`);
      logger.error(`Content: ${content.substring(0, 500)}`);
      return [];
    }
  }

  /**
   * Find best price
   */
  private findBestPrice(products: PriceResult[]): SearchResult['bestPrice'] {
    if (products.length === 0) return undefined;

    const availableProducts = products.filter(p => p.availability && p.price > 0);
    if (availableProducts.length === 0) return undefined;

    const bestProduct = availableProducts.reduce((min, product) =>
      product.price < min.price ? product : min
    );

    const avgPrice = availableProducts.reduce((sum, p) => sum + p.price, 0) / availableProducts.length;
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
    return products.sort((a, b) => {
      if (!a.availability && b.availability) return 1;
      if (a.availability && !b.availability) return -1;
      return a.price - b.price;
    });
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

export const geminiService = new GeminiPriceSearchService();

