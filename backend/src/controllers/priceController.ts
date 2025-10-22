import { Request, Response } from 'express';
import { db } from '@/config/database';
import { logger } from '@/utils/logger';
import { CustomError } from '@/middleware/errorHandler';

interface AuthRequest extends Request {
  user?: any;
}

// Get price history for a product
export const getPriceHistory = async (req: Request, res: Response): Promise<void> => {
  try {
    const { productId } = req.params;
    const { months = 6, storeId } = req.query;

    const startDate = new Date();
    startDate.setMonth(startDate.getMonth() - parseInt(months as string));

    let query = db('price_history')
      .where('product_id', productId)
      .where('recorded_at', '>=', startDate)
      .orderBy('recorded_at', 'asc');

    if (storeId) {
      query = query.where('store_id', storeId as string);
    }

    const priceHistory = await query;

    res.status(200).json({
      success: true,
      data: priceHistory
    });
  } catch (error) {
    logger.error('Error getting price history:', error);
    throw new CustomError('Failed to get price history', 500);
  }
};

// Get user's price alerts
export const getPriceAlerts = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const alerts = await db('price_alerts')
      .where('user_id', userId)
      .join('products', 'price_alerts.product_id', 'products.id')
      .select(
        'price_alerts.*',
        'products.name as product_name',
        'products.brand as product_brand',
        'products.images as product_images'
      )
      .orderBy('price_alerts.created_at', 'desc');

    res.status(200).json({
      success: true,
      data: alerts
    });
  } catch (error) {
    logger.error('Error getting price alerts:', error);
    throw error;
  }
};

// Create price alert
export const createPriceAlert = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { productId, targetPrice, storeId } = req.body;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    if (!productId || !targetPrice) {
      throw new CustomError('Product ID and target price are required', 400);
    }

    // Check if product exists
    const product = await db('products').where('id', productId).first();

    if (!product) {
      throw new CustomError('Product not found', 404);
    }

    // Check if alert already exists
    const existingAlert = await db('price_alerts')
      .where({
        user_id: userId,
        product_id: productId,
        store_id: storeId || null
      })
      .first();

    if (existingAlert) {
      throw new CustomError('Price alert already exists for this product', 409);
    }

    // Create alert
    const [alert] = await db('price_alerts')
      .insert({
        user_id: userId,
        product_id: productId,
        target_price: targetPrice,
        store_id: storeId || null,
        is_active: true,
        created_at: new Date()
      })
      .returning('*');

    logger.info(`Price alert created: ${alert.id}`);

    res.status(201).json({
      success: true,
      data: alert
    });
  } catch (error) {
    logger.error('Error creating price alert:', error);
    throw error;
  }
};

// Delete price alert
export const deletePriceAlert = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { id } = req.params;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const deleted = await db('price_alerts')
      .where({ id, user_id: userId })
      .del();

    if (!deleted) {
      throw new CustomError('Price alert not found', 404);
    }

    logger.info(`Price alert deleted: ${id}`);

    res.status(200).json({
      success: true,
      message: 'Price alert deleted successfully'
    });
  } catch (error) {
    logger.error('Error deleting price alert:', error);
    throw error;
  }
};

