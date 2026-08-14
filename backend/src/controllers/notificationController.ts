import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';

export const getNotificationSettings = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    let settings = await prisma.notificationSetting.findUnique({
      where: { userId: userId! },
    });

    if (!settings) {
      settings = await prisma.notificationSetting.create({
        data: {
          userId: userId!,
          upcomingActions: true,
          dueActions: true,
          goalMilestones: true,
          progressSummaries: true,
          weeklyReflection: true,
          preferredTime: '08:00 AM',
        },
      });
    }

    return res.status(200).json({ notificationSetting: settings });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to fetch notification settings' });
  }
};

export const updateNotificationSettings = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const {
      upcomingActions,
      dueActions,
      goalMilestones,
      progressSummaries,
      weeklyReflection,
      preferredTime,
    } = req.body;

    const settings = await prisma.notificationSetting.upsert({
      where: { userId: userId! },
      update: {
        ...(upcomingActions !== undefined && { upcomingActions }),
        ...(dueActions !== undefined && { dueActions }),
        ...(goalMilestones !== undefined && { goalMilestones }),
        ...(progressSummaries !== undefined && { progressSummaries }),
        ...(weeklyReflection !== undefined && { weeklyReflection }),
        ...(preferredTime && { preferredTime }),
      },
      create: {
        userId: userId!,
        upcomingActions: upcomingActions ?? true,
        dueActions: dueActions ?? true,
        goalMilestones: goalMilestones ?? true,
        progressSummaries: progressSummaries ?? true,
        weeklyReflection: weeklyReflection ?? true,
        preferredTime: preferredTime || '08:00 AM',
      },
    });

    return res.status(200).json({
      message: 'Notification preferences updated',
      notificationSetting: settings,
    });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update notification settings' });
  }
};
