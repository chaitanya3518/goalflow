import { Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import { prisma } from '../utils/prisma';
import { generateToken } from '../utils/jwt';
import { AuthRequest } from '../middleware/auth';

export const register = async (req: Request, res: Response) => {
  try {
    const { email, password, name, mainObjective } = req.body;

    if (!email || !password || !name) {
      return res.status(400).json({ message: 'Email, password, and name are required' });
    }

    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      return res.status(400).json({ message: 'User already exists with this email' });
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = await prisma.user.create({
      data: {
        email,
        passwordHash,
        name,
        mainObjective: mainObjective || 'Build consistent habits and achieve personal growth',
        onboardingCompleted: true,
        preference: {
          create: {
            preferredSchedule: 'evening',
            preferredDays: JSON.stringify(['Monday', 'Wednesday', 'Friday', 'Sunday']),
            workingFrequency: '4 times per week',
            progressStyle: 'percentage',
          },
        },
        notificationSetting: {
          create: {
            upcomingActions: true,
            dueActions: true,
            goalMilestones: true,
            progressSummaries: true,
            weeklyReflection: true,
          },
        },
      },
      include: {
        preference: true,
        notificationSetting: true,
      },
    });

    const token = generateToken({ userId: user.id, email: user.email });

    return res.status(201).json({
      message: 'User registered successfully',
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        mainObjective: user.mainObjective,
        onboardingCompleted: user.onboardingCompleted,
        preference: user.preference,
        notificationSetting: user.notificationSetting,
      },
    });
  } catch (error) {
    console.error('Register error:', error);
    return res.status(500).json({ message: 'Server error during registration' });
  }
};

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ message: 'Email and password are required' });
    }

    const user = await prisma.user.findUnique({
      where: { email },
      include: {
        preference: true,
        notificationSetting: true,
      },
    });

    if (!user) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    const token = generateToken({ userId: user.id, email: user.email });

    return res.status(200).json({
      message: 'Login successful',
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        avatarUrl: user.avatarUrl,
        mainObjective: user.mainObjective,
        onboardingCompleted: user.onboardingCompleted,
        preference: user.preference,
        notificationSetting: user.notificationSetting,
      },
    });
  } catch (error) {
    console.error('Login error:', error);
    return res.status(500).json({ message: 'Server error during login' });
  }
};

export const getMe = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: {
        preference: true,
        notificationSetting: true,
      },
    });

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    return res.status(200).json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        avatarUrl: user.avatarUrl,
        mainObjective: user.mainObjective,
        onboardingCompleted: user.onboardingCompleted,
        preference: user.preference,
        notificationSetting: user.notificationSetting,
      },
    });
  } catch (error) {
    return res.status(500).json({ message: 'Error fetching profile' });
  }
};
