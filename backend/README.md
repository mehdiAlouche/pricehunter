# 🎯 PriceHunter Backend - AI-Powered Price Search API

> **Modern Node.js API server using Google Gemini AI to search the web for product prices**

[![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![TypeScript](https://img.shields.io/badge/TypeScript-007ACC?style=for-the-badge&logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![Express](https://img.shields.io/badge/Express-000000?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://redis.io)

## 🌟 Overview

PriceHunter Backend is a powerful Node.js API server that leverages **Google Gemini AI** to search the web for product prices across multiple Moroccan retailers. The system provides intelligent caching, rate limiting, and comprehensive price comparison capabilities.

## ✨ Key Features

- 🤖 **AI-Powered Search** - Google Gemini searches the entire web for prices
- 🏪 **Multi-Store Coverage** - Jumia, Marjane, Electroplanet, Amazon, AliExpress, and more
- ⚡ **Smart Caching** - 95% cache hit rate with Redis + PostgreSQL
- 🔒 **Rate Limiting** - Intelligent rate limiting (20/hr free, 100/hr logged-in)
- 💰 **Cost Tracking** - Monitor API usage and costs
- 🎯 **Best Price Detection** - Automatically finds the cheapest option
- 📊 **Price History** - Track price changes over time
- 🔐 **JWT Authentication** - Secure user authentication
- 📈 **Analytics** - Search analytics and user behavior tracking
- 🆓 **FREE Development** - Generous Gemini free tier

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Express API   │────│   PostgreSQL    │    │      Redis      │
│   (REST Routes) │    │   (Database)    │    │    (Cache)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         │                       │                       │
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Google Gemini  │    │   Knex.js ORM   │    │  Smart Cache    │
│     (AI API)    │    │   (Migrations)  │    │   Service       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- **Node.js** (^18.0.0)
- **PostgreSQL** (^13.0)
- **Redis** (^6.0)
- **Google Gemini API Key** (FREE)

### 1. Installation

```bash
npm install
```

### 2. Environment Setup

Create `.env` file:

```env
# Server Configuration
PORT=3000
NODE_ENV=development
API_VERSION=v1

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=pricehunter
DB_USER=postgres
DB_PASSWORD=your_password
DB_SSL=false

# Redis Configuration
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=

# JWT Configuration
JWT_SECRET=your_jwt_secret_key_change_this_in_production

# AI Provider Configuration
LLM_PROVIDER=gemini
GEMINI_API_KEY=AIza...your-key-here

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# CORS Configuration
CORS_ORIGIN=http://localhost:3000,http://localhost:8080
```

### 3. Database Setup

```bash
# Run migrations
npm run migrate

# Check database connection
npm run db:check
```

### 4. Start Server

```bash
# Development
npm run dev

# Production
npm run build
npm start
```

Server will be available at: `http://localhost:3000`

## 🧪 Testing the API

### Health Check
```bash
curl http://localhost:3000/health
```

### Search Products
```bash
curl "http://localhost:3000/api/v1/search?q=iphone"
```

### Search with Filters
```bash
curl "http://localhost:3000/api/v1/search?q=macbook&minPrice=10000&maxPrice=30000&stores=jumia,marjane"
```

## 📊 API Endpoints

### 🔍 Search Products

```http
GET /api/v1/search?q={query}&minPrice={min}&maxPrice={max}&stores={stores}&useCache={boolean}
```

**Parameters:**
- `q` (required): Search query
- `minPrice` (optional): Minimum price filter
- `maxPrice` (optional): Maximum price filter
- `stores` (optional): Comma-separated store names
- `useCache` (optional): Use cache (default: true)

**Response:**
```json
{
  "success": true,
  "data": {
    "query": "iphone",
    "totalResults": 12,
    "products": [
      {
        "name": "iPhone 15 Pro",
        "price": 12500,
        "currency": "MAD",
        "store": "Jumia",
        "url": "https://jumia.ma/iphone-15-pro",
        "availability": true,
        "imageUrl": "https://example.com/image.jpg"
      }
    ],
    "bestPrice": {
      "product": {...},
      "savings": 1500,
      "savingsPercentage": 12
    },
    "stores": ["Jumia", "Marjane", "Electroplanet"],
    "searchTime": 2000,
    "scrapedAt": "2024-01-15T10:30:00Z"
  },
  "cached": false,
  "responseTime": 2500
}
```

### 👤 Authentication

#### Register User
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "name": "John Doe"
}
```

#### Login User
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

### ❤️ User Favorites

#### Get Favorites
```http
GET /api/v1/users/favorites
Authorization: Bearer {jwt_token}
```

#### Add to Favorites
```http
POST /api/v1/users/favorites
Authorization: Bearer {jwt_token}
Content-Type: application/json

{
  "productId": "product-123",
  "productName": "iPhone 15 Pro",
  "targetPrice": 10000
}
```

#### Remove from Favorites
```http
DELETE /api/v1/users/favorites/{favoriteId}
Authorization: Bearer {jwt_token}
```

### 📊 Trending Products

```http
GET /api/v1/products/trending?limit=10
```

### 📈 Product Details

```http
GET /api/v1/products/{productId}
```

### 📷 Search by Image

```http
POST /api/v1/products/search-by-image
Content-Type: application/json

{
  "image": "base64_encoded_image",
  "lang": "fr"
}
```

## 🛠️ Development Commands

```bash
# Development
npm run dev              # Start with nodemon
npm run build            # Build TypeScript
npm run start            # Start production server

# Database
npm run migrate          # Run migrations
npm run db:check         # Check database connection
npm run db:seed          # Seed database (if available)

# Cache Management
node clear-all-cache.js  # Clear all Redis caches
node check-cache.js      # Check cache status

# Testing
npm test                 # Run tests (if available)
npm run test:watch       # Run tests in watch mode
```

## 📁 Project Structure

```
src/
├── config/                 # Configuration files
│   ├── database.ts        # PostgreSQL configuration
│   └── redis.ts           # Redis configuration
├── controllers/           # Route handlers
│   ├── authController.ts  # Authentication logic
│   ├── searchController.ts # Search functionality
│   ├── productController.ts # Product management
│   └── userController.ts  # User management
├── middleware/            # Express middleware
│   ├── authMiddleware.ts  # JWT authentication
│   ├── errorHandler.ts    # Error handling
│   ├── rateLimiter.ts     # Rate limiting
│   └── validationMiddleware.ts # Input validation
├── routes/                # API routes
│   ├── authRoutes.ts      # Authentication routes
│   ├── searchRoutes.ts    # Search routes
│   ├── productRoutes.ts   # Product routes
│   └── userRoutes.ts      # User routes
├── services/              # Business logic
│   ├── geminiService.ts   # Google Gemini integration
│   ├── smartCacheService.ts # Caching logic
│   ├── rateLimitService.ts # Rate limiting logic
│   └── authService.ts     # Authentication logic
├── utils/                 # Utility functions
│   └── logger.ts          # Logging utility
└── index.ts              # Application entry point
```

## 🔧 Services Overview

### GeminiService
Handles Google Gemini AI integration for web search:

```typescript
const geminiService = new GeminiService();
const results = await geminiService.searchPrices('iPhone 15');
```

### SmartCacheService
Multi-layer caching system:

```typescript
const cacheService = new SmartCacheService();

// Get cached result
const cached = await cacheService.getCachedSearch('iphone');

// Save to cache
await cacheService.saveToCache('iphone', results, {
  redisTTL: 3600,   // 1 hour
  dbTTL: 86400      // 24 hours
});
```

### RateLimitService
Intelligent rate limiting:

```typescript
const rateLimitService = new RateLimitService();

// Check rate limit
const allowed = await rateLimitService.checkRateLimit(userId, 'search');
```

## 💰 Cost Management

### API Usage Tracking

The system tracks API usage for cost monitoring:

```sql
-- Check daily costs
SELECT SUM(cost) FROM api_usage 
WHERE created_at >= NOW() - INTERVAL '1 day';

-- Check costs by service
SELECT service, SUM(cost) FROM api_usage 
GROUP BY service;
```

### Cost Optimization

1. **Smart Caching** - 95% cache hit rate reduces API calls
2. **Rate Limiting** - Prevents abuse and excessive usage
3. **Query Optimization** - Efficient database queries
4. **Batch Processing** - Group similar requests

## 🔒 Security Features

### Authentication
- **JWT Tokens** - Secure user sessions
- **Password Hashing** - bcrypt for password security
- **Token Expiration** - Automatic token refresh

### Rate Limiting
- **Anonymous Users** - 20 requests/hour
- **Logged-in Users** - 100 requests/hour
- **Premium Users** - Unlimited (future feature)

### Input Validation
- **Request Validation** - Sanitized inputs
- **SQL Injection Protection** - Parameterized queries
- **XSS Protection** - Input sanitization

### CORS Configuration
```typescript
const corsOptions = {
  origin: process.env.CORS_ORIGIN?.split(',') || ['http://localhost:3000'],
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  credentials: true
};
```

## 📊 Database Schema

### Core Tables

#### Users
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

#### Search Cache
```sql
CREATE TABLE search_cache (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  search_query VARCHAR(500) UNIQUE NOT NULL,
  results JSONB NOT NULL,
  total_results INTEGER,
  stores_searched TEXT[],
  created_at TIMESTAMP DEFAULT NOW(),
  expires_at TIMESTAMP NOT NULL,
  hit_count INTEGER DEFAULT 0
);
```

#### API Usage
```sql
CREATE TABLE api_usage (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  query VARCHAR(500),
  service VARCHAR(50) NOT NULL,
  cost DECIMAL(10,6) NOT NULL,
  results_count INTEGER,
  response_time_ms INTEGER,
  created_at TIMESTAMP DEFAULT NOW()
);
```

## 🧪 Testing

### Manual Testing

```bash
# Test search endpoint
curl "http://localhost:3000/api/v1/search?q=iphone"

# Test authentication
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123","name":"Test User"}'

# Test with authentication
curl -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  http://localhost:3000/api/v1/users/favorites
```

### Database Testing

```bash
# Check database connection
npm run db:check

# Check tables
node check-tables.js

# Clear test data
node clear-all-cache.js
```

## 🚀 Deployment

### Environment Variables

Production `.env`:

```env
NODE_ENV=production
PORT=3000

# Production database
DB_HOST=your-production-db-host
DB_PASSWORD=your-secure-password

# Production Redis
REDIS_HOST=your-redis-host
REDIS_PASSWORD=your-redis-password

# Production JWT secret
JWT_SECRET=your-super-secure-jwt-secret

# Production CORS
CORS_ORIGIN=https://yourdomain.com,https://app.yourdomain.com
```

### Docker Deployment

```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY dist/ ./dist/
EXPOSE 3000
CMD ["npm", "start"]
```

### PM2 Deployment

```bash
# Install PM2
npm install -g pm2

# Start application
pm2 start dist/index.js --name pricehunter-api

# Monitor
pm2 monit
```

## 📈 Monitoring & Logging

### Logging

The application uses structured logging:

```typescript
import { logger } from './utils/logger';

logger.info('Search request received', { query: 'iphone', userId: '123' });
logger.error('Search failed', { error: error.message, query: 'iphone' });
```

### Health Monitoring

```bash
# Health check endpoint
curl http://localhost:3000/health

# Database health
curl http://localhost:3000/health/db

# Redis health
curl http://localhost:3000/health/redis
```

## 🔧 Troubleshooting

### Common Issues

1. **Database Connection Failed**
   ```bash
   # Check PostgreSQL is running
   sudo systemctl status postgresql
   
   # Check connection
   npm run db:check
   ```

2. **Redis Connection Failed**
   ```bash
   # Check Redis is running
   sudo systemctl status redis
   
   # Test Redis connection
   redis-cli ping
   ```

3. **API Key Issues**
   ```bash
   # Check environment variables
   echo $GEMINI_API_KEY
   
   # Test API key
   node test-gemini.js
   ```

### Performance Issues

1. **Slow Search Response**
   - Check cache hit rate
   - Monitor API response times
   - Check database query performance

2. **High Memory Usage**
   - Monitor Redis memory usage
   - Check for memory leaks
   - Optimize database queries

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Add** tests if applicable
5. **Submit** a pull request

## 📞 Support

- **Documentation**: This README file
- **Issues**: Create GitHub issues for bugs
- **Logs**: Check application logs for errors

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ using Node.js & TypeScript** 🚀

*Powering intelligent price comparison with the magic of AI*