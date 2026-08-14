import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';
import { recalculateGoalStatus } from '../services/goalStatusService';

export const getGoals = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const { category, status } = req.query;

    const whereClause: any = { userId };
    if (category && category !== 'All') {
      whereClause.category = category as string;
    }
    if (status && status !== 'All') {
      whereClause.status = status as string;
    }

    const goals = await prisma.goal.findMany({
      where: whereClause,
      include: {
        milestones: {
          include: {
            actions: true,
          },
        },
        actions: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    // Dynamic status update check on load
    const updatedGoals = await Promise.all(
      goals.map(async (goal) => {
        const calculated = await recalculateGoalStatus(goal.id);
        return {
          ...goal,
          status: calculated.status,
          progressPercentage: calculated.progressPercentage,
        };
      })
    );

    return res.status(200).json({ goals: updatedGoals });
  } catch (error) {
    console.error('Get goals error:', error);
    return res.status(500).json({ message: 'Failed to fetch goals' });
  }
};

export const getGoalById = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;

    const goal = await prisma.goal.findFirst({
      where: { id, userId },
      include: {
        milestones: {
          include: {
            actions: true,
          },
          orderBy: { targetDate: 'asc' },
        },
        actions: {
          orderBy: { dueDate: 'asc' },
        },
        reflections: {
          orderBy: { weekStartDate: 'desc' },
        },
      },
    });

    if (!goal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    // Recalculate status dynamically
    const calculated = await recalculateGoalStatus(goal.id);

    return res.status(200).json({
      goal: {
        ...goal,
        status: calculated.status,
        progressPercentage: calculated.progressPercentage,
        metrics: {
          completedActions: calculated.completedActions,
          totalActions: calculated.totalActions,
          missedActions: calculated.missedActions,
        },
      },
    });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to fetch goal details' });
  }
};

export const createGoal = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const {
      title,
      description,
      category,
      customCategory,
      priority,
      startDate,
      targetDate,
      frequency,
      preferredDays,
      preferredTime,
      targetDurationMinutes,
    } = req.body;

    if (!title || !description || !targetDate) {
      return res.status(400).json({ message: 'Title, description, and target date are required' });
    }

    const goal = await prisma.goal.create({
      data: {
        userId: userId!,
        title,
        description,
        category: category || 'Personal',
        customCategory: customCategory || null,
        priority: priority || 'Medium',
        startDate: startDate ? new Date(startDate) : new Date(),
        targetDate: new Date(targetDate),
        frequency: frequency || 'Weekly',
        preferredDays: typeof preferredDays === 'string' ? preferredDays : JSON.stringify(preferredDays || ['Monday', 'Wednesday', 'Friday']),
        preferredTime: preferredTime || '08:00 PM',
        targetDurationMinutes: targetDurationMinutes ? parseInt(targetDurationMinutes, 10) : 30,
        status: 'ON_TRACK',
        progressPercentage: 0,
      },
    });

    return res.status(201).json({ message: 'Goal created successfully', goal });
  } catch (error) {
    console.error('Create goal error:', error);
    return res.status(500).json({ message: 'Failed to create goal' });
  }
};

export const updateGoal = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;
    const {
      title,
      description,
      category,
      customCategory,
      priority,
      targetDate,
      frequency,
      preferredDays,
      preferredTime,
      targetDurationMinutes,
      status,
    } = req.body;

    const existingGoal = await prisma.goal.findFirst({ where: { id, userId } });
    if (!existingGoal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    const updatedGoal = await prisma.goal.update({
      where: { id },
      data: {
        ...(title && { title }),
        ...(description && { description }),
        ...(category && { category }),
        ...(customCategory !== undefined && { customCategory }),
        ...(priority && { priority }),
        ...(targetDate && { targetDate: new Date(targetDate) }),
        ...(frequency && { frequency }),
        ...(preferredDays && { preferredDays: typeof preferredDays === 'string' ? preferredDays : JSON.stringify(preferredDays) }),
        ...(preferredTime && { preferredTime }),
        ...(targetDurationMinutes && { targetDurationMinutes: parseInt(targetDurationMinutes, 10) }),
        ...(status && { status }),
      },
    });

    await recalculateGoalStatus(id);

    return res.status(200).json({ message: 'Goal updated successfully', goal: updatedGoal });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update goal' });
  }
};

export const updateGoalStatus = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;
    const { status } = req.body; // PAUSED, COMPLETED, ON_TRACK

    const existingGoal = await prisma.goal.findFirst({ where: { id, userId } });
    if (!existingGoal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    const updatedGoal = await prisma.goal.update({
      where: { id },
      data: { status },
    });

    return res.status(200).json({ message: `Goal status updated to ${status}`, goal: updatedGoal });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update goal status' });
  }
};

export const deleteGoal = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const userId = req.user?.userId;

    const existingGoal = await prisma.goal.findFirst({ where: { id, userId } });
    if (!existingGoal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    await prisma.goal.delete({ where: { id } });

    return res.status(200).json({ message: 'Goal deleted successfully' });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to delete goal' });
  }
};
