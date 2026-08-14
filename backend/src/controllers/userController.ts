import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';

export const updateProfile = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const { name, mainObjective, avatarUrl } = req.body;

    const updatedUser = await prisma.user.update({
      where: { id: userId },
      data: {
        ...(name && { name }),
        ...(mainObjective && { mainObjective }),
        ...(avatarUrl !== undefined && { avatarUrl }),
      },
      include: {
        preference: true,
        notificationSetting: true,
      },
    });

    return res.status(200).json({ user: updatedUser });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update profile' });
  }
};

export const completeOnboarding = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const {
      name,
      mainObjective,
      preferredSchedule,
      preferredDays,
      workingFrequency,
      personalConstraints,
      progressStyle,
      initialGoalTitle,
      initialGoalCategory,
    } = req.body;

    // Update user info
    const updatedUser = await prisma.user.update({
      where: { id: userId },
      data: {
        ...(name && { name }),
        ...(mainObjective && { mainObjective }),
        onboardingCompleted: true,
      },
    });

    // Update preferences
    const preference = await prisma.preference.upsert({
      where: { userId: userId! },
      update: {
        preferredSchedule: preferredSchedule || 'evening',
        preferredDays: typeof preferredDays === 'string' ? preferredDays : JSON.stringify(preferredDays || ['Monday', 'Wednesday', 'Friday', 'Sunday']),
        workingFrequency: workingFrequency || '4 times per week',
        personalConstraints: personalConstraints || '',
        progressStyle: progressStyle || 'percentage',
      },
      create: {
        userId: userId!,
        preferredSchedule: preferredSchedule || 'evening',
        preferredDays: typeof preferredDays === 'string' ? preferredDays : JSON.stringify(preferredDays || ['Monday', 'Wednesday', 'Friday', 'Sunday']),
        workingFrequency: workingFrequency || '4 times per week',
        personalConstraints: personalConstraints || '',
        progressStyle: progressStyle || 'percentage',
      },
    });

    // Create initial goal if provided during onboarding
    if (initialGoalTitle) {
      const now = new Date();
      const targetDate = new Date();
      targetDate.setDate(now.getDate() + 30); // Default 30-day target

      const newGoal = await prisma.goal.create({
        data: {
          userId: userId!,
          title: initialGoalTitle,
          description: `Onboarding goal: ${initialGoalTitle}`,
          category: initialGoalCategory || 'Personal',
          priority: 'High',
          startDate: now,
          targetDate: targetDate,
          frequency: workingFrequency || 'Weekly',
          preferredDays: typeof preferredDays === 'string' ? preferredDays : JSON.stringify(preferredDays || ['Monday', 'Wednesday', 'Friday']),
          preferredTime: preferredSchedule === 'morning' ? '07:00 AM' : '08:00 PM',
          targetDurationMinutes: 30,
          status: 'ON_TRACK',
          progressPercentage: 0,
        },
      });

      // Create initial sample milestone and actions
      const milestone = await prisma.milestone.create({
        data: {
          goalId: newGoal.id,
          title: 'Initial Setup & Routine Establishment',
          description: 'Get started with daily consistent actions',
          targetDate: new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000),
        },
      });

      await prisma.action.createMany({
        data: [
          {
            goalId: newGoal.id,
            milestoneId: milestone.id,
            title: `First Session: ${initialGoalTitle}`,
            description: 'Kick off your new habit with a 30-minute focused session',
            dueDate: now,
            preferredTime: preferredSchedule === 'morning' ? '07:00 AM' : '08:00 PM',
            estimatedDurationMinutes: 30,
            status: 'UPCOMING',
          },
          {
            goalId: newGoal.id,
            milestoneId: milestone.id,
            title: `Follow-up Practice`,
            description: 'Review progress and stay consistent',
            dueDate: new Date(now.getTime() + 2 * 24 * 60 * 60 * 1000),
            preferredTime: preferredSchedule === 'morning' ? '07:00 AM' : '08:00 PM',
            estimatedDurationMinutes: 30,
            status: 'UPCOMING',
          },
        ],
      });
    }

    return res.status(200).json({
      message: 'Onboarding completed successfully',
      user: updatedUser,
      preference,
    });
  } catch (error) {
    console.error('Onboarding error:', error);
    return res.status(500).json({ message: 'Failed to complete onboarding' });
  }
};
