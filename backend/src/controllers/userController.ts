import { Request, Response } from 'express';
import { db } from '@/config/database';
import { logger } from '@/utils/logger';
import { CustomError } from '@/middleware/errorHandler';
import bcrypt from 'bcryptjs';

interface AuthRequest extends Request {
  user?: any;
}

// Get user profile
export const getUserProfile = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const user = await db('users')
      .where('id', userId)
      .select('id', 'email', 'name', 'phone', 'language', 'currency', 'created_at', 'updated_at')
      .first();

    if (!user) {
      throw new CustomError('User not found', 404);
    }

    res.status(200).json({
      success: true,
      data: user
    });
  } catch (error) {
    logger.error('Error getting user profile:', error);
    throw error;
  }
};

// Update user profile
export const updateUserProfile = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { name, phone, language, currency, password } = req.body;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const updateData: any = {
      updated_at: new Date()
    };

    if (name) updateData.name = name;
    if (phone) updateData.phone = phone;
    if (language) updateData.language = language;
    if (currency) updateData.currency = currency;

    // If password is being updated, hash it
    if (password) {
      updateData.password = await bcrypt.hash(password, 10);
    }

    const [user] = await db('users')
      .where('id', userId)
      .update(updateData)
      .returning(['id', 'email', 'name', 'phone', 'language', 'currency', 'updated_at']);

    if (!user) {
      throw new CustomError('User not found', 404);
    }

    logger.info(`User profile updated: ${userId}`);

    res.status(200).json({
      success: true,
      data: user
    });
  } catch (error) {
    logger.error('Error updating user profile:', error);
    throw error;
  }
};

// Get user favorites
export const getUserFavorites = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { page = 1, limit = 20 } = req.query;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const offset = (parseInt(page as string) - 1) * parseInt(limit as string);

    const favorites = await db('user_favorites')
      .where('user_favorites.user_id', userId)
      .join('products', 'user_favorites.product_id', 'products.id')
      .select(
        'user_favorites.id as favorite_id',
        'user_favorites.created_at as favorited_at',
        'products.*'
      )
      .orderBy('user_favorites.created_at', 'desc')
      .limit(parseInt(limit as string))
      .offset(offset);

    // Get total count
    const [totalCount] = await db('user_favorites')
      .where('user_id', userId)
      .count('* as count');

    res.status(200).json({
      success: true,
      data: {
        favorites,
        pagination: {
          page: parseInt(page as string),
          limit: parseInt(limit as string),
          total: parseInt(String(totalCount?.['count'] || '0')),
          pages: Math.ceil(parseInt(String(totalCount?.['count'] || '0')) / parseInt(limit as string))
        }
      }
    });
  } catch (error) {
    logger.error('Error getting user favorites:', error);
    throw error;
  }
};

// Add product to favorites
export const addToFavorites = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { productId } = req.params;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    // Check if product exists
    const product = await db('products').where('id', productId).first();

    if (!product) {
      throw new CustomError('Product not found', 404);
    }

    // Check if already in favorites
    const existingFavorite = await db('user_favorites')
      .where({
        user_id: userId,
        product_id: productId
      })
      .first();

    if (existingFavorite) {
      throw new CustomError('Product already in favorites', 409);
    }

    // Add to favorites
    const [favorite] = await db('user_favorites')
      .insert({
        user_id: userId,
        product_id: productId,
        created_at: new Date()
      })
      .returning('*');

    logger.info(`Product added to favorites: ${productId} by user ${userId}`);

    res.status(201).json({
      success: true,
      data: favorite
    });
  } catch (error) {
    logger.error('Error adding to favorites:', error);
    throw error;
  }
};

// Remove product from favorites
export const removeFromFavorites = async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const userId = req.user?.id;
    const { productId } = req.params;

    if (!userId) {
      throw new CustomError('User not authenticated', 401);
    }

    const deleted = await db('user_favorites')
      .where({
        user_id: userId,
        product_id: productId
      })
      .del();

    if (!deleted) {
      throw new CustomError('Favorite not found', 404);
    }

    logger.info(`Product removed from favorites: ${productId} by user ${userId}`);

    res.status(200).json({
      success: true,
      message: 'Product removed from favorites'
    });
  } catch (error) {
    logger.error('Error removing from favorites:', error);
    throw error;
  }
};

