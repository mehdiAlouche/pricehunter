import { logger } from '@/utils/logger';
import { SearchResult, PriceResult } from './perplexityService';

/**
 * Mock LLM Service for FREE Development Testing
 * Simulates LLM responses without API calls
 * Perfect for development when you don't have API keys!
 */
export class MockLLMService {
  private mockDatabase: Record<string, PriceResult[]> = {
    'iphone': [
      {
        name: 'iPhone 15 Pro Max 256GB',
        price: 12999,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/apple-iphone-15-pro-max',
        availability: true,
        originalPrice: 14999,
        discount: 13
      },
      {
        name: 'iPhone 15 Pro Max 256GB',
        price: 13499,
        currency: 'MAD',
        store: 'Marjane',
        url: 'https://www.marjanemall.ma/iphone-15-pro-max',
        availability: true
      },
      {
        name: 'iPhone 15 Pro 128GB',
        price: 11299,
        currency: 'MAD',
        store: 'Electroplanet',
        url: 'https://www.electroplanet.ma/iphone-15-pro',
        availability: true
      },
      {
        name: 'iPhone 15 256GB',
        price: 9999,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/apple-iphone-15',
        availability: true,
        originalPrice: 10999,
        discount: 9
      }
    ],
    'macbook': [
      {
        name: 'MacBook Air M2 256GB',
        price: 11499,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/apple-macbook-air-m2',
        imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500&h=500&fit=crop',
        availability: true,
        originalPrice: 12999,
        discount: 12
      },
      {
        name: 'MacBook Air M2 256GB',
        price: 11999,
        currency: 'MAD',
        store: 'Marjane',
        url: 'https://www.marjanemall.ma/macbook-air-m2',
        imageUrl: 'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=500&h=500&fit=crop',
        availability: true
      },
      {
        name: 'MacBook Pro 14" M3',
        price: 24999,
        currency: 'MAD',
        store: 'Electroplanet',
        url: 'https://www.electroplanet.ma/macbook-pro-14-m3',
        imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500&h=500&fit=crop',
        availability: true
      },
      {
        name: 'MacBook Air M1 256GB',
        price: 8999,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/apple-macbook-air-m1',
        imageUrl: 'https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=500&h=500&fit=crop',
        availability: true,
        originalPrice: 9999,
        discount: 10
      }
    ],
    'laptop': [
      {
        name: 'HP Pavilion 15 i5 8GB 256GB',
        price: 5999,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/hp-pavilion-15',
        availability: true
      },
      {
        name: 'Dell Inspiron 15 i7 16GB 512GB',
        price: 7999,
        currency: 'MAD',
        store: 'Electroplanet',
        url: 'https://www.electroplanet.ma/dell-inspiron-15',
        availability: true
      },
      {
        name: 'Lenovo IdeaPad 3 i5 8GB 256GB',
        price: 5499,
        currency: 'MAD',
        store: 'Marjane',
        url: 'https://www.marjanemall.ma/lenovo-ideapad-3',
        availability: true
      }
    ],
    'samsung': [
      {
        name: 'Samsung Galaxy S24 Ultra 256GB',
        price: 13999,
        currency: 'MAD',
        store: 'Jumia',
        url: 'https://www.jumia.ma/samsung-galaxy-s24-ultra',
        availability: true,
        originalPrice: 15999,
        discount: 13
      },
      {
        name: 'Samsung Galaxy S24 Ultra 256GB',
        price: 14499,
        currency: 'MAD',
        store: 'Electroplanet',
        url: 'https://www.electroplanet.ma/samsung-s24-ultra',
        availability: true
      },
      {
        name: 'Samsung Galaxy S24 128GB',
        price: 9999,
        currency: 'MAD',
        store: 'Marjane',
        url: 'https://www.marjanemall.ma/samsung-s24',
        availability: true
      }
    ]
  };

  async searchPrices(query: string): Promise<SearchResult> {
    const startTime = Date.now();
    
    logger.info(`🔄 Mock LLM: Simulating search for "${query}" (FREE - No API calls)`);

    // Simulate API delay (realistic)
    await new Promise(resolve => setTimeout(resolve, 1500 + Math.random() * 1000));

    // Find matching products
    const normalizedQuery = query.toLowerCase().trim();
    let products: PriceResult[] = [];

    // Check for direct matches
    for (const [key, items] of Object.entries(this.mockDatabase)) {
      if (normalizedQuery.includes(key) || key.includes(normalizedQuery)) {
        products = [...items];
        break;
      }
    }

    // If no match, return generic laptop results
    if (products.length === 0 && normalizedQuery.length > 2) {
      products = this.mockDatabase['laptop'] || [];
      logger.info(`Using generic laptop results for: ${query}`);
    }

    // Add some variation to prices (simulate real-time changes)
    products = products.map(p => ({
      ...p,
      price: Math.round((p.price + (Math.random() * 200 - 100)) * 100) / 100
    }));

    const bestPrice = this.findBestPrice(products);
    const stores = [...new Set(products.map(p => p.store))];
    const searchTime = Date.now() - startTime;

    logger.info(`✓ Mock LLM returned ${products.length} products from ${stores.length} stores in ${searchTime}ms`);

    return {
      query,
      totalResults: products.length,
      products: this.sortByPrice(products),
      bestPrice,
      searchTime,
      stores,
      scrapedAt: new Date().toISOString()
    };
  }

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

  private sortByPrice(products: PriceResult[]): PriceResult[] {
    return products.sort((a, b) => a.price - b.price);
  }
}

export const mockLLMService = new MockLLMService();

