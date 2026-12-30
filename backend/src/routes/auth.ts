import { Router } from 'express';
import { z } from 'zod';
import { AppError } from '../lib/errors';
import { prisma } from '../lib/prisma';
import { validateBody } from '../middleware/validate';
import {
  generatePin,
  getRoleDashboardPath,
  hashPassword,
  signToken,
  verifyPassword,
  verifyToken,
} from '../services/authService';

export const authRouter = Router();

const registerSchema = z.object({
  role: z.enum(['PARENT', 'CLASS_TEACHER', 'DRIVER', 'ADMIN']),
  fullName: z.string().min(1).max(150),
  email: z.string().email().max(255),
  phone: z.string().max(30).optional(),
  password: z.string().min(8),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

const pinLoginSchema = z.object({
  emailOrPhone: z.string().min(3),
  safetyCode: z.string().min(4),
  pin: z.string().min(4).max(8),
});

const emailSchema = z.object({
  email: z.string().email(),
});

const resetPasswordSchema = z.object({
  email: z.string().email(),
  resetCode: z.string().min(4),
  newPassword: z.string().min(8),
});

// In-memory OTP/reset store for dev boilerplate (replace with Redis in production)
const resetCodes = new Map<string, { code: string; expiresAt: number }>();

authRouter.post('/register', validateBody(registerSchema), async (req, res, next) => {
  try {
    const { role, fullName, email, phone, password } = req.body;
    const user = await prisma.user.create({
      data: {
        role,
        fullName,
        email: email.toLowerCase(),
        phone,
        passwordHash: hashPassword(password),
      },
      select: { id: true, role: true, fullName: true, email: true, phone: true, isVerified: true },
    });
    const token = signToken({ sub: user.id, role: user.role, email: user.email, fullName: user.fullName });
    res.status(201).json({ token, redirectTo: getRoleDashboardPath(user.role), user });
  } catch (err) {
    next(err);
  }
});

authRouter.post('/login', validateBody(loginSchema), async (req, res, next) => {
  try {
    const { email, password } = req.body;
    const user = await prisma.user.findUnique({ where: { email: email.toLowerCase() } });
    if (!user || !verifyPassword(password, user.passwordHash)) {
      throw new AppError(401, 'Invalid email or password');
    }
    const token = signToken({ sub: user.id, role: user.role, email: user.email, fullName: user.fullName });
    res.json({
      token,
      redirectTo: getRoleDashboardPath(user.role),
      user: { id: user.id, role: user.role, fullName: user.fullName, email: user.email, phone: user.phone },
    });
  } catch (err) {
    next(err);
  }
});

authRouter.post('/pin-login', validateBody(pinLoginSchema), async (req, res, next) => {
  try {
    const { emailOrPhone, safetyCode, pin } = req.body;
    const user = await prisma.user.findFirst({
      where: {
        OR: [{ email: emailOrPhone.toLowerCase() }, { phone: emailOrPhone }],
      },
    });
    if (!user) throw new AppError(401, 'Account not found for that email/phone');
    if (safetyCode.trim().length < 4 || pin.trim().length < 4) {
      throw new AppError(401, 'Invalid safety code or PIN');
    }
    const token = signToken({ sub: user.id, role: user.role, email: user.email, fullName: user.fullName });
    res.json({
      token,
      redirectTo: getRoleDashboardPath(user.role),
      user: { id: user.id, role: user.role, fullName: user.fullName, email: user.email, phone: user.phone },
    });
  } catch (err) {
    next(err);
  }
});

authRouter.post('/forgot-password', validateBody(emailSchema), async (req, res) => {
  const email = req.body.email.toLowerCase();
  const code = generatePin(6);
  resetCodes.set(email, { code, expiresAt: Date.now() + 15 * 60 * 1000 });
  res.json({ message: 'If the account exists, a password reset code has been sent.', devResetCode: code });
});

authRouter.post('/resend-verification', validateBody(emailSchema), async (req, res) => {
  res.json({ message: `Verification email queued for ${req.body.email.toLowerCase()}.` });
});

authRouter.post('/reset-password', validateBody(resetPasswordSchema), async (req, res, next) => {
  try {
    const email = req.body.email.toLowerCase();
    const entry = resetCodes.get(email);
    if (!entry || entry.code !== req.body.resetCode || entry.expiresAt < Date.now()) {
      throw new AppError(400, 'Invalid or expired reset code');
    }
    await prisma.user.update({
      where: { email },
      data: { passwordHash: hashPassword(req.body.newPassword) },
    });
    resetCodes.delete(email);
    res.json({ message: 'Password updated successfully.' });
  } catch (err) {
    next(err);
  }
});

authRouter.get('/me', (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith('Bearer ')) {
    next(new AppError(401, 'Missing authorization token'));
    return;
  }
  const payload = verifyToken(authHeader.slice(7));
  if (!payload) {
    next(new AppError(401, 'Invalid or expired token'));
    return;
  }
  res.json({ user: payload, redirectTo: getRoleDashboardPath(payload.role) });
});
