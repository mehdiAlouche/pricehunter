import { Request, Response, NextFunction } from 'express';
import Joi from 'joi';
import { CustomError } from './errorHandler';

export const validateProduct = (req: Request, _res: Response, next: NextFunction): void => {
  const schema = Joi.object({
    name: Joi.string().required().min(1).max(255),
    brand: Joi.string().required().min(1).max(100),
    category: Joi.string().required().min(1).max(100),
    description: Joi.string().optional(),
    images: Joi.array().items(Joi.string().uri()).optional(),
    barcode: Joi.string().optional(),
    specifications: Joi.object().optional(),
    price: Joi.number().positive().optional()
  });

  const { error } = schema.validate(req.body);
  if (error) {
    throw new CustomError(error.details[0]?.message || 'Validation error', 400);
  }
  next();
};

export const validateUser = (req: Request, _res: Response, next: NextFunction): void => {
  const schema = Joi.object({
    email: Joi.string().email().required(),
    password: Joi.string().min(6).required(),
    name: Joi.string().min(1).max(100).required(),
    phone: Joi.string().optional(),
    language: Joi.string().valid('fr', 'ar', 'en').default('fr'),
    currency: Joi.string().valid('MAD', 'USD', 'EUR').default('MAD')
  });

  const { error } = schema.validate(req.body);
  if (error) {
    throw new CustomError(error.details[0]?.message || 'Validation error', 400);
  }
  next();
};
