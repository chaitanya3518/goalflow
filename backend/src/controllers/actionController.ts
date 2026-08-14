import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';
import { recalculateGoalStatus } from '../services/goalStatusService';

export const getTodayActions = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    const userGoals = await prisma.goal.findMany({
      where: { userId },
      select: { id: true },
    });
    const goalIds = userGoals.map((g) => g.id);

    const startOfDay = new Date();
    startOfDay.setHours(0, 0, 0, 0);

    const endOfDay = new Date();
    endOfDay.setHours(23, 59, 59, 999);

    const actions = await prisma.action.findMany({
      where: {
        goalId: { in: goalIds },
        dueDate: {
          gte: startOfDay,
          lte: endOfDay,
        },
      },
      include: {
        goal: {
          select: {
            id: true,
            title: true,
            category: true,
            priority: true,
          },
        },
        milestone: {
          select: {
            id: true,
            title: true,
          },
        },
      },
      orderBy: { dueDate: 'asc' },
    });

    // If no actions for today, fetch upcoming actions or generate daily routine view
    let resultActions = actions;
    if (resultActions.length === 0) {
      resultActions = await prisma.action.findMany({
        where: {
          goalId: { in: goalIds },
          status: { in: ['UPCOMING', 'IN_PROGRESS'] },
        },
        include: {
          goal: {
            select: {
              id: true,
              title: true,
              category: true,
              priority: true,
            },
          },
          milestone: {
            select: {
              id: true,
              title: true,
            },
          },
        },
        take: 10,
        orderBy: { dueDate: 'asc' },
      });
    }

    return res.status(200).json({ actions: resultActions });
  } catch (error) {
    console.error('Get today actions error:', error);
    return res.status(500).json({ message: "Failed to fetch today's actions" });
  }
};

export const getCalendarActions = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const { startDate, endDate } = req.query;

    const userGoals = await prisma.goal.findMany({
      where: { userId },
      select: { id: true, title: true, category: true },
    });
    const goalIds = userGoals.map((g) => g.id);

    const start = startDate ? new Date(startDate as string) : new Date(Date.now() - 15 * 24 * 60 * 60 * 1000);
    const end = endDate ? new Date(endDate as string) : new Date(Date.now() + 15 * 24 * 60 * 60 * 1000);

    const actions = await prisma.action.findMany({
      where: {
        goalId: { in: goalIds },
        dueDate: {
          gte: start,
          lte: end,
        },
      },
      include: {
        goal: true,
        milestone: true,
      },
      orderBy: { dueDate: 'asc' },
    });

    const milestones = await prisma.milestone.findMany({
      where: {
        goalId: { in: goalIds },
        targetDate: {
          gte: start,
          lte: end,
        },
      },
      include: {
        goal: true,
      },
    });

    return res.status(200).json({ actions, milestones });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to fetch calendar schedule' });
  }
};

export const createAction = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const {
      goalId,
      milestoneId,
      title,
      description,
      dueDate,
      preferredTime,
      estimatedDurationMinutes,
      frequency,
      difficulty,
      priority,
    } = req.body;

    if (!goalId || !title || !dueDate) {
      return res.status(400).json({ message: 'Goal ID, title, and due date are required' });
    }

    const goal = await prisma.goal.findFirst({ where: { id: goalId, userId } });
    if (!goal) {
      return res.status(404).json({ message: 'Goal not found' });
    }

    const action = await prisma.action.create({
      data: {
        goalId,
        milestoneId: milestoneId || null,
        title,
        description: description || null,
        dueDate: new Date(dueDate),
        preferredTime: preferredTime || '08:00 PM',
        estimatedDurationMinutes: estimatedDurationMinutes ? parseInt(estimatedDurationMinutes, 10) : 30,
        frequency: frequency || 'Once',
        difficulty: difficulty || 'Medium',
        priority: priority || 'Medium',
        status: 'UPCOMING',
      },
    });

    await recalculateGoalStatus(goalId);

    return res.status(201).json({ message: 'Action created successfully', action });
  } catch (error) {
    console.error('Create action error:', error);
    return res.status(500).json({ message: 'Failed to create action' });
  }
};

export const updateActionStatus = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const { status } = req.body; // UPCOMING, IN_PROGRESS, COMPLETED, MISSED, SKIPPED

    const existingAction = await prisma.action.findUnique({ where: { id } });
    if (!existingAction) {
      return res.status(404).json({ message: 'Action not found' });
    }

    const completedAt = status === 'COMPLETED' ? new Date() : null;

    const action = await prisma.action.update({
      where: { id },
      data: {
        status,
        completedAt,
      },
    });

    // Check if associated milestone should be marked completed
    if (action.milestoneId && status === 'COMPLETED') {
      const siblingActions = await prisma.action.findMany({
        where: { milestoneId: action.milestoneId },
      });
      const allSiblingCompleted = siblingActions.every((a) => a.status === 'COMPLETED');
      if (allSiblingCompleted && siblingActions.length > 0) {
        await prisma.milestone.update({
          where: { id: action.milestoneId },
          data: { isCompleted: true },
        });
      }
    }

    const updatedGoal = await recalculateGoalStatus(action.goalId);

    return res.status(200).json({
      message: `Action marked as ${status}`,
      action,
      goalStatus: updatedGoal.status,
      goalProgress: updatedGoal.progressPercentage,
    });
  } catch (error) {
    console.error('Update action status error:', error);
    return res.status(500).json({ message: 'Failed to update action status' });
  }
};

export const updateAction = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const {
      title,
      description,
      dueDate,
      preferredTime,
      estimatedDurationMinutes,
      difficulty,
      priority,
      status,
    } = req.body;

    const action = await prisma.action.update({
      where: { id },
      data: {
        ...(title && { title }),
        ...(description !== undefined && { description }),
        ...(dueDate && { dueDate: new Date(dueDate) }),
        ...(preferredTime && { preferredTime }),
        ...(estimatedDurationMinutes && { estimatedDurationMinutes: parseInt(estimatedDurationMinutes, 10) }),
        ...(difficulty && { difficulty }),
        ...(priority && { priority }),
        ...(status && { status }),
      },
    });

    await recalculateGoalStatus(action.goalId);

    return res.status(200).json({ message: 'Action updated successfully', action });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to update action' });
  }
};

export const deleteAction = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;

    const action = await prisma.action.findUnique({ where: { id } });
    if (!action) {
      return res.status(404).json({ message: 'Action not found' });
    }

    const goalId = action.goalId;
    await prisma.action.delete({ where: { id } });

    await recalculateGoalStatus(goalId);

    return res.status(200).json({ message: 'Action deleted successfully' });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to delete action' });
  }
};
