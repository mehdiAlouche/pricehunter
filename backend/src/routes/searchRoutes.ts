import { Router } from 'express';
import { asyncHandler } from '@/middleware/errorHandler';
import { searchRateLimiter } from '@/middleware/rateLimiter';

import {
  searchByText,
  searchByImage,
  getSearchSuggestions
} from '@/controllers/searchController';

const router = Router();

// Main search endpoint - GET /api/v1/search?q=laptop
router.get('/', searchRateLimiter, asyncHandler(searchByText));

// Alternative endpoints
router.get('/text', searchRateLimiter, asyncHandler(searchByText));
router.post('/image', searchRateLimiter, asyncHandler(searchByImage));
router.get('/suggestions', asyncHandler(getSearchSuggestions));

export default router;
