import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import compression from 'compression';
import { createServer } from 'http';
import { Server } from 'socket.io';
import dotenv from 'dotenv';

import { connectDatabase } from '@/config/database';
import { connectRedis } from '@/config/redis';
import { logger } from '@/utils/logger';
import { errorHandler } from '@/middleware/errorHandler';
import { rateLimiter } from '@/middleware/rateLimiter';

// Import routes
import productRoutes from '@/routes/productRoutes';
import userRoutes from '@/routes/userRoutes';
import authRoutes from '@/routes/authRoutes';
import priceRoutes from '@/routes/priceRoutes';
import searchRoutes from '@/routes/searchRoutes';

// Load environment variables
dotenv.config();

const app = express();
const server = createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env['CORS_ORIGIN']?.split(',') || ['http://localhost:3000'],
    methods: ['GET', 'POST']
  }
});

const PORT = process.env['PORT'] || 3000;
const NODE_ENV = process.env['NODE_ENV'] || 'development';

// Middleware
app.use(helmet());
app.use(compression());
// Allow all localhost origins in development (for Flutter Web random ports)
const isDevelopment = NODE_ENV === 'development';
app.use(cors({
  origin: isDevelopment 
    ? (origin, callback) => {
        // Allow any localhost origin in development
        if (!origin || origin.startsWith('http://localhost:')) {
          callback(null, true);
        } else {
          callback(null, false);
        }
      }
    : (process.env['CORS_ORIGIN']?.split(',') || ['http://localhost:3000']),
  credentials: true
}));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));
app.use(morgan('combined', { stream: { write: (message) => logger.info(message.trim()) } }));
app.use(rateLimiter);

// Health check endpoint
app.get('/health', (_req, res) => {
  res.status(200).json({
    status: 'OK',
    timestamp: new Date().toISOString(),
    environment: NODE_ENV,
    version: process.env['npm_package_version'] || '1.0.0'
  });
});

// API routes
app.use(`/api/${process.env['API_VERSION'] || 'v1'}/products`, productRoutes);
app.use(`/api/${process.env['API_VERSION'] || 'v1'}/users`, userRoutes);
app.use(`/api/${process.env['API_VERSION'] || 'v1'}/auth`, authRoutes);
app.use(`/api/${process.env['API_VERSION'] || 'v1'}/prices`, priceRoutes);
app.use(`/api/${process.env['API_VERSION'] || 'v1'}/search`, searchRoutes);

// Socket.io connection handling
io.on('connection', (socket) => {
  logger.info(`Client connected: ${socket.id}`);

  socket.on('subscribe_to_product', (productId: string) => {
    socket.join(`product_${productId}`);
    logger.info(`Client ${socket.id} subscribed to product ${productId}`);
  });

  socket.on('unsubscribe_from_product', (productId: string) => {
    socket.leave(`product_${productId}`);
    logger.info(`Client ${socket.id} unsubscribed from product ${productId}`);
  });

  socket.on('disconnect', () => {
    logger.info(`Client disconnected: ${socket.id}`);
  });
});

// Error handling middleware
app.use(errorHandler);

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
    path: req.originalUrl
  });
});

// Start server
async function startServer() {
  try {
    // Connect to database
    await connectDatabase();
    logger.info('Database connected successfully');

    // Connect to Redis
    await connectRedis();
    logger.info('Redis connected successfully');
    // Start server - Listen on all network interfaces for real device debugging
    server.listen(Number(PORT), '0.0.0.0', () => {
      logger.info(`🚀 Server running on port ${PORT} in ${NODE_ENV} mode`);
      logger.info(`📊 Health check: http://localhost:${PORT}/health`);
      logger.info(`🔗 API Base URL: http://localhost:${PORT}/api/${process.env['API_VERSION'] || 'v1'}`);
      logger.info(`📱 Real device URL: http://192.168.1.15:${PORT}/api/${process.env['API_VERSION'] || 'v1'}`);
    });
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
}

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info('SIGTERM received, shutting down gracefully');
  server.close(() => {
    logger.info('Process terminated');
    process.exit(0);
  });
});

process.on('SIGINT', () => {
  logger.info('SIGINT received, shutting down gracefully');
  server.close(() => {
    logger.info('Process terminated');
    process.exit(0);
  });
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});

// Handle uncaught exceptions
process.on('uncaughtException', (error) => {
  logger.error('Uncaught Exception:', error);
  process.exit(1);
});

startServer();
