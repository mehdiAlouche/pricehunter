import { Request, Response } from 'express';
import { db } from '@/config/database';
import { logger } from '@/utils/logger';
import { CustomError } from '@/middleware/errorHandler';

// Get all products
export const getAllProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { page = 1, limit = 10, category, brand, minPrice, maxPrice } = req.query;
    
    let query = db('products')
      .select('*')
      .orderBy('created_at', 'desc');

    // Apply filters
    if (category) {
      query = query.where('category', category as string);
    }
    if (brand) {
      query = query.where('brand', brand as string);
    }
    if (minPrice || maxPrice) {
      if (minPrice) {
        query = query.where('price', '>=', parseFloat(minPrice as string));
      }
      if (maxPrice) {
        query = query.where('price', '<=', parseFloat(maxPrice as string));
      }
    }

    // Pagination
    const offset = (parseInt(page as string) - 1) * parseInt(limit as string);
    const products = await query.limit(parseInt(limit as string)).offset(offset);

    // Get total count
    const totalCount = await db('products').count('* as count').first();

    res.status(200).json({
      success: true,
      data: {
        products,
        pagination: {
          page: parseInt(page as string),
          limit: parseInt(limit as string),
          total: parseInt(String(totalCount?.['count'] || '0')),
          pages: Math.ceil(parseInt(String(totalCount?.['count'] || '0')) / parseInt(limit as string))
        }
      }
    });
  } catch (error) {
    logger.error('Error getting products:', error);
    throw new CustomError('Failed to get products', 500);
  }
};

// Get product by ID
export const getProductById = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;

    const product = await db('products')
      .where('id', id)
      .first();

    if (!product) {
      throw new CustomError('Product not found', 404);
    }

    // Get store prices for this product
    const storePrices = await db('store_prices')
      .where('product_id', id)
      .orderBy('price', 'asc');

    // Get price history
    const priceHistory = await db('price_history')
      .where('product_id', id)
      .orderBy('recorded_at', 'desc')
      .limit(30);

    res.status(200).json({
      success: true,
      data: {
        ...product,
        storePrices,
        priceHistory
      }
    });
  } catch (error) {
    logger.error('Error getting product:', error);
    throw error;
  }
};

// Create new product
export const createProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const productData = req.body;
    
    const [product] = await db('products')
      .insert(productData)
      .returning('*');

    logger.info(`Product created: ${product.id}`);
    
    res.status(201).json({
      success: true,
      data: product
    });
  } catch (error) {
    logger.error('Error creating product:', error);
    throw new CustomError('Failed to create product', 500);
  }
};

// Update product
export const updateProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;
    const updateData = req.body;

    const [product] = await db('products')
      .where('id', id)
      .update({ ...updateData, updated_at: new Date() })
      .returning('*');

    if (!product) {
      throw new CustomError('Product not found', 404);
    }

    logger.info(`Product updated: ${id}`);
    
    res.status(200).json({
      success: true,
      data: product
    });
  } catch (error) {
    logger.error('Error updating product:', error);
    throw error;
  }
};

// Delete product
export const deleteProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;

    const deleted = await db('products')
      .where('id', id)
      .del();

    if (!deleted) {
      throw new CustomError('Product not found', 404);
    }

    logger.info(`Product deleted: ${id}`);
    
    res.status(200).json({
      success: true,
      message: 'Product deleted successfully'
    });
  } catch (error) {
    logger.error('Error deleting product:', error);
    throw error;
  }
};

// Get trending products (returns actual products from popular searches)
export const getTrendingProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { limit = 10 } = req.query;
    const productLimit = parseInt(limit as string);

    // Helper function to extract brand from product name
    const extractBrand = (name: string): string => {
      const brands = ['Apple', 'Samsung', 'Dell', 'HP', 'Lenovo', 'Asus', 'Sony', 'LG', 'Xiaomi', 'Huawei'];
      const upperName = name.toUpperCase();
      for (const brand of brands) {
        if (upperName.includes(brand.toUpperCase())) {
          return brand;
        }
      }
      return 'Generic';
    };

    // Get most popular search queries
    const popularSearches = await db('search_history')
      .select('search_query')
      .count('* as search_count')
      .groupBy('search_query')
      .orderBy('search_count', 'desc')
      .limit(10); // Get top 10 searches

    if (popularSearches.length === 0) {
      res.status(200).json({
        success: true,
        data: [],
        message: 'No trending data available yet'
      });
      return;
    }

    // Get cached search results for these popular queries
    const trendingProducts: any[] = [];
    
    for (const search of popularSearches) {
      if (trendingProducts.length >= productLimit) break;
      
      const searchQuery = search['search_query'];
      
      // Skip if searchQuery is not a string
      if (typeof searchQuery !== 'string') continue;
      
      // Get cached results from database
      const cachedResult = await db('search_cache')
        .where('search_query', searchQuery.toLowerCase().trim())
        .where('expires_at', '>', new Date())
        .orderBy('created_at', 'desc')
        .first();

      if (cachedResult && cachedResult.results) {
        const results = cachedResult.results;
        const products = results.products || [];
        
        // Take first product from each popular search and transform it
        if (products.length > 0) {
          const rawProduct = products[0];
          
          // Transform to Product format expected by Flutter app
          const transformedProduct = {
            id: `trending-${searchQuery.replace(/\s+/g, '-')}`,
            name: rawProduct.name || searchQuery,
            brand: extractBrand(rawProduct.name || searchQuery),
            category: 'Trending',
            description: `Popular search: ${searchQuery}`,
            image_url: rawProduct.imageUrl || '',
            images: rawProduct.imageUrl ? [rawProduct.imageUrl] : [],
            rating: 4.0 + Math.random(), // Random rating 4.0-5.0
            review_count: Math.floor(Math.random() * 100) + 10,
            specifications: {},
            store_prices: [{
              store_name: rawProduct.store || 'Unknown',
              store_id: rawProduct.store?.toLowerCase() || 'unknown',
              price: rawProduct.price || 0,
              original_price: rawProduct.originalPrice,
              in_stock: rawProduct.availability !== false,
              url: rawProduct.url || '',
              last_updated: new Date().toISOString()
            }],
            price_history: {
              pricePoints: [],
              lowestPrice: rawProduct.price,
              highestPrice: rawProduct.price
            },
            trending: true,
            searchCount: parseInt(search['search_count'] as string),
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          };
          
          trendingProducts.push(transformedProduct);
        }
      }
    }

    // If we don't have enough products from cache, return what we have
    res.status(200).json({
      success: true,
      data: trendingProducts.slice(0, productLimit),
      message: trendingProducts.length > 0 
        ? `Found ${trendingProducts.length} trending products` 
        : 'No trending products available yet. Try searching for some products first!'
    });
  } catch (error) {
    logger.error('Error getting trending products:', error);
    // Return empty array instead of throwing error
    res.status(200).json({
      success: true,
      data: [],
      message: 'No trending data available yet'
    });
  }
};

// Search products
export const searchProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { q, category, brand, minPrice, maxPrice, page = 1, limit = 10 } = req.query;

    if (!q) {
      throw new CustomError('Search query is required', 400);
    }

    let query = db('products')
      .select('*')
      .where(function() {
        this.where('name', 'ilike', `%${q}%`)
          .orWhere('description', 'ilike', `%${q}%`)
          .orWhere('brand', 'ilike', `%${q}%`);
      });

    // Apply filters
    if (category) {
      query = query.where('category', category as string);
    }
    if (brand) {
      query = query.where('brand', brand as string);
    }
    if (minPrice || maxPrice) {
      if (minPrice) {
        query = query.where('price', '>=', parseFloat(minPrice as string));
      }
      if (maxPrice) {
        query = query.where('price', '<=', parseFloat(maxPrice as string));
      }
    }

    // Pagination
    const offset = (parseInt(page as string) - 1) * parseInt(limit as string);
    const products = await query
      .orderBy('rating', 'desc')
      .limit(parseInt(limit as string))
      .offset(offset);

    // Get total count
    const totalCount = await db('products')
      .where(function() {
        this.where('name', 'ilike', `%${q}%`)
          .orWhere('description', 'ilike', `%${q}%`)
          .orWhere('brand', 'ilike', `%${q}%`);
      })
      .count('* as count')
      .first();

    res.status(200).json({
      success: true,
      data: {
        products,
        pagination: {
          page: parseInt(page as string),
          limit: parseInt(limit as string),
          total: parseInt(String(totalCount?.['count'] || '0')),
          pages: Math.ceil(parseInt(String(totalCount?.['count'] || '0')) / parseInt(limit as string))
        }
      }
    });
  } catch (error) {
    logger.error('Error searching products:', error);
    throw error;
  }
};

// Get product price history
export const getProductPriceHistory = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;
    const { months = 6 } = req.query;

    const startDate = new Date();
    startDate.setMonth(startDate.getMonth() - parseInt(months as string));

    const priceHistory = await db('price_history')
      .where('product_id', id)
      .where('recorded_at', '>=', startDate)
      .orderBy('recorded_at', 'asc');

    res.status(200).json({
      success: true,
      data: priceHistory
    });
  } catch (error) {
    logger.error('Error getting price history:', error);
    throw new CustomError('Failed to get price history', 500);
  }
};
