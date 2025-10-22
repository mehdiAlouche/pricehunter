import { Router } from 'express';
import { asyncHandler } from '@/middleware/errorHandler';
import { validateUser } from '@/middleware/validationMiddleware';

import {
  register,
  login,
  logout
} from '@/controllers/authController';

const router = Router();

router.post('/register', validateUser, asyncHandler(register));
router.post('/login', asyncHandler(login));
router.post('/logout', asyncHandler(logout));

export default router;
