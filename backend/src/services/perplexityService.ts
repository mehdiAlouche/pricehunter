import axios from 'axios';
import { logger } from '@/utils/logger';

export interface PriceResult {
  name: string;
  price: number;
  currency: string;
  store: string;
  url: string;
  imageUrl?: string;
  availability?: boolean;
  originalPrice?: number;
  discount?: number;
}

export interface SearchResult {
  query: string;
  totalResults: number;
  products: PriceResult[];
  bestPrice?: {
    product: PriceResult;
    savings?: number;
    savingsPercentage?: number;
  } | undefined;
  searchTime: number;
  stores: string[];
  scrapedAt: string;
}

export class PerplexityPriceSearchService {
  private apiKey: string;
  private baseUrl = 'https://api.perplexity.ai/chat/completions';
  private model = 'llama-3.1-sonar-large-128k-online'; // Web-enabled model

  constructor() {
    this.apiKey = process.env['PERPLEXITY_API_KEY'] || '';
    
    if (!this.apiKey) {
      logger.warn('PERPLEXITY_API_KEY not found in environment variables');
    }
  }

  /**
   * Search for product prices across Moroccan and international stores
   */
  async searchPrices(query: string): Promise<SearchResult> {
    const startTime = Date.now();
    
    try {
      if (!this.apiKey) {
        throw new Error('Perplexity API key not configured');
      }

      logger.info(`🤖 Perplexity API: Searching for "${query}"`);

      const prompt = this.buildSearchPrompt(query);
      
      const response = await axios.post(
        this.baseUrl,
        {
          model: this.model,
          messages: [
            {
              role: 'system',
              content: 'You are a price comparison assistant for Morocco. Search the web for current product prices and return accurate, structured JSON data. Always include Moroccan stores like Jumia.ma, Electroplanet.ma, Marjanemall.ma when available.'
            },
            {
              role: 'user',
              content: prompt
            }
          ],
          temperature: 0.2, // Low temperature for factual, consistent responses
          max_tokens: 2000,
          return_citations: true
        },
        {
          headers: {
            'Authorization': `Bearer ${this.apiKey}`,
            'Content-Type': 'application/json'
          },
          timeout: 30000
        }
      );

      const messageContent = response.data.choices[0].message.content;
      // const citations = response.data.citations || []; // For future use

      // Extract JSON from response
      const products = this.extractProductsFromResponse(messageContent);

      if (products.length === 0) {
        logger.warn(`No products found by Perplexity for: ${query}`);
      }

      // Calculate best price
      const bestPrice = this.findBestPrice(products);

      // Get unique stores
      const stores = [...new Set(products.map(p => p.store))];

      const searchTime = Date.now() - startTime;

      logger.info(`✓ Perplexity found ${products.length} products from ${stores.length} stores in ${searchTime}ms`);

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
      logger.error(`✗ Perplexity API error: ${error.message}`);
      
      if (error.response?.status === 401) {
        logger.error('Invalid Perplexity API key');
      } else if (error.response?.status === 429) {
        logger.error('Perplexity API rate limit exceeded');
      }

      // Return empty result instead of throwing
      return {
        query,
        totalResults: 0,
        products: [],
        searchTime,
        stores: [],
        scrapedAt: new Date().toISOString()
      };
    }
  }

  /**
   * Build optimized search prompt
   */
  private buildSearchPrompt(query: string): string {
    return `Find current prices for "${query}" in Morocco.

Search these Moroccan online stores (if available):
- Jumia.ma
- Marjanemall.ma
- Electroplanet.ma
- Biougnach.ma

Also check international stores that ship to Morocco:
- Amazon
- AliExpress

Return ONLY a valid JSON array (no markdown, no explanation) with this structure:
[
  {
    "name": "exact product name",
    "price": numeric_price_value,
    "currency": "MAD",
    "store": "store name",
    "url": "direct product URL",
    "availability": true,
    "originalPrice": optional_original_price,
    "discount": optional_discount_percentage
  }
]

Important:
- Convert all prices to MAD (1 USD ≈ 10 MAD, 1 EUR ≈ 11 MAD)
- Include 8-12 best results
- Only include products currently available
- Ensure all URLs are valid and direct product links
- Price should be numeric (e.g., 12999 not "12,999 MAD")`;
  }

  /**
   * Extract products from LLM response
   */
  private extractProductsFromResponse(content: string): PriceResult[] {
    try {
      // Try to find JSON array in response
      const jsonMatch = content.match(/\[[\s\S]*\]/);
      
      if (!jsonMatch) {
        logger.warn('No JSON array found in Perplexity response');
        logger.warn(`Response preview: ${content.substring(0, 200)}`);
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
      logger.error(`Error parsing Perplexity response: ${error.message}`);
      return [];
    }
  }

  /**
   * Find the best price among products
   */
  private findBestPrice(products: PriceResult[]): SearchResult['bestPrice'] {
    if (products.length === 0) return undefined;

    const availableProducts = products.filter(p => p.availability && p.price > 0);
    if (availableProducts.length === 0) return undefined;

    const bestProduct = availableProducts.reduce((min, product) =>
      product.price < min.price ? product : min
    );

    // Calculate savings compared to average price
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
   * Sort products by price (ascending)
   */
  private sortByPrice(products: PriceResult[]): PriceResult[] {
    return products.sort((a, b) => {
      if (!a.availability && b.availability) return 1;
      if (a.availability && !b.availability) return -1;
      return a.price - b.price;
    });
  }
}

export const perplexityService = new PerplexityPriceSearchService();

