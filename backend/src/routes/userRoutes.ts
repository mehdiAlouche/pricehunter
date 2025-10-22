import { Router } from 'express';
import { asyncHandler } from '@/middleware/errorHandler';
import { authMiddleware } from '@/middleware/authMiddleware';
import { validateUser } from '@/middleware/validationMiddleware';

import {
  getUserProfile,
  updateUserProfile,
  getUserFavorites,
  addToFavorites,
  removeFromFavorites
} from '@/controllers/userController';

const router = Router();

// All user routes require authentication
router.use(authMiddleware);

router.get('/profile', asyncHandler(getUserProfile));
router.put('/profile', validateUser, asyncHandler(updateUserProfile));
router.get('/favorites', asyncHandler(getUserFavorites));
router.post('/favorites/:productId', asyncHandler(addToFavorites));
router.delete('/favorites/:productId', asyncHandler(removeFromFavorites));

export default router;
