import { Router } from 'express';
import { asyncHandler } from '@/middleware/errorHandler';
import { authMiddleware } from '@/middleware/authMiddleware';
import { validateProduct } from '@/middleware/validationMiddleware';

import {
  getAllProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct,
  getTrendingProducts,
  searchProducts,
  getProductPriceHistory
} from '@/controllers/productController';

const router = Router();

// Public routes
router.get('/', asyncHandler(getAllProducts));
router.get('/trending', asyncHandler(getTrendingProducts));
router.get('/search', asyncHandler(searchProducts));
router.get('/:id', asyncHandler(getProductById));
router.get('/:id/price-history', asyncHandler(getProductPriceHistory));

// Protected routes (require authentication)
router.post('/', authMiddleware, validateProduct, asyncHandler(createProduct));
router.put('/:id', authMiddleware, validateProduct, asyncHandler(updateProduct));
router.delete('/:id', authMiddleware, asyncHandler(deleteProduct));

export default router;
