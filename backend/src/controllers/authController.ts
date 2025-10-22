import { Request, Response } from 'express';
import { db } from '@/config/database';
import { logger } from '@/utils/logger';
import { CustomError } from '@/middleware/errorHandler';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

// Register new user
export const register = async (req: Request, res: Response): Promise<void> => {
  try {
    const { email, password, name, phone, language = 'fr', currency = 'MAD' } = req.body;

    // Check if user already exists
    const existingUser = await db('users')
      .where('email', email)
      .first();

    if (existingUser) {
      throw new CustomError('User already exists with this email', 409);
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create user
    const [user] = await db('users')
      .insert({
        email,
        password: hashedPassword,
        name,
        phone,
        language,
        currency,
        created_at: new Date(),
        updated_at: new Date()
      })
      .returning(['id', 'email', 'name', 'phone', 'language', 'currency', 'created_at']);

    // Generate JWT token
    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env['JWT_SECRET'] || 'your_jwt_secret_key_here',
      { expiresIn: '7d' }
    );

    logger.info(`User registered: ${user.email}`);

    res.status(201).json({
      success: true,
      data: {
        user,
        token
      }
    });
  } catch (error) {
    logger.error('Error registering user:', error);
    throw error;
  }
};

// Login user
export const login = async (req: Request, res: Response): Promise<void> => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      throw new CustomError('Email and password are required', 400);
    }

    // Find user
    const user = await db('users')
      .where('email', email)
      .first();

    if (!user) {
      throw new CustomError('Invalid credentials', 401);
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.password);

    if (!isPasswordValid) {
      throw new CustomError('Invalid credentials', 401);
    }

    // Generate JWT token
    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env['JWT_SECRET'] || 'your_jwt_secret_key_here',
      { expiresIn: '7d' }
    );

    // Remove password from response
    const { password: _pwd, ...userWithoutPassword } = user;

    logger.info(`User logged in: ${user.email}`);

    res.status(200).json({
      success: true,
      data: {
        user: userWithoutPassword,
        token
      }
    });
  } catch (error) {
    logger.error('Error logging in:', error);
    throw error;
  }
};

// Logout user
export const logout = async (_req: Request, res: Response): Promise<void> => {
  try {
    // In a stateless JWT system, logout is handled client-side by removing the token
    // However, you could implement token blacklisting here if needed
    
    res.status(200).json({
      success: true,
      message: 'Logged out successfully'
    });
  } catch (error) {
    logger.error('Error logging out:', error);
    throw new CustomError('Failed to logout', 500);
  }
};

