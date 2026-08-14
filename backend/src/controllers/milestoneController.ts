import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';
import { recalculateGoalStatus } from '../services/goalStatusService';

export const createMilestone = async (req: AuthRequest, res: Response) => {
  try {
    const { goalId, title, description, targetDate } = req.body;
    const userId = req.user?.userId;

    const goal = await prisma.goal.findFirst({ where: { id: goalId, userId } });
    if (!goal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    const milestone = await prisma.milestone.create({
      data: {
        goalId,
        title,
        description,
        targetDate: new Date(targetDate),
        isCompleted: false,
      },
    });

    return res.status(201).json({ message: 'Milestone created', milestone });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to create milestone' });
  }
};

export const updateMilestone = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const { title, description, targetDate, isCompleted } = req.body;

    const milestone = await prisma.milestone.update({
      where: { id },
      data: {
        ...(title && { title }),
        ...(description !== undefined && { description }),
        ...(targetDate && { targetDate: new Date(targetDate) }),
        ...(isCompleted !== undefined && { isCompleted }),
      },
    });

    await recalculateGoalStatus(milestone.goalId);

    return res.status(200).json({ message: 'Milestone updated', milestone });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update milestone' });
  }
};

export const deleteMilestone = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;

    const milestone = await prisma.milestone.findUnique({ where: { id } });
    if (!milestone) {
      return res.status(404).json({ message: 'Milestone not found' });
    }

    const goalId = milestone.goalId;
    await prisma.milestone.delete({ where: { id } });

    await recalculateGoalStatus(goalId);

    return res.status(200).json({ message: 'Milestone deleted' });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to delete milestone' });
  }
};
