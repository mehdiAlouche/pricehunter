import { Router } from 'express';
import { asyncHandler } from '@/middleware/errorHandler';
import { authMiddleware } from '@/middleware/authMiddleware';

import {
  getPriceHistory,
  getPriceAlerts,
  createPriceAlert,
  deletePriceAlert
} from '@/controllers/priceController';

const router = Router();

// Public routes
router.get('/:productId/history', asyncHandler(getPriceHistory));

// Protected routes
router.use(authMiddleware);
router.get('/alerts', asyncHandler(getPriceAlerts));
router.post('/alerts', asyncHandler(createPriceAlert));
router.delete('/alerts/:id', asyncHandler(deletePriceAlert));

export default router;
