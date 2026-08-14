import { Response } from 'express';
import { prisma } from '../utils/prisma';
import { AuthRequest } from '../middleware/auth';

export const getReflections = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    const reflections = await prisma.reflection.findMany({
      where: { userId },
      include: {
        goal: {
          select: {
            id: true,
            title: true,
            category: true,
          },
        },
      },
      orderBy: { weekStartDate: 'desc' },
    });

    return res.status(200).json({ reflections });
  } catch (error) {
    return res.status(500).json({ message: 'Failed to fetch reflections' });
  }
};

export const getWeeklyReflectionSummary = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    const userGoals = await prisma.goal.findMany({
      where: { userId },
      include: {
        actions: true,
      },
    });

    const now = new Date();
    const startOfWeek = new Date();
    startOfWeek.setDate(now.getDate() - now.getDay() + (now.getDay() === 0 ? -6 : 1)); // Monday
    startOfWeek.setHours(0, 0, 0, 0);

    const endOfWeek = new Date(startOfWeek);
    endOfWeek.setDate(startOfWeek.getDate() + 6);
    endOfWeek.setHours(23, 59, 59, 999);

    const allActions = userGoals.flatMap((g) => g.actions);
    const thisWeekActions = allActions.filter(
      (a) => new Date(a.dueDate) >= startOfWeek && new Date(a.dueDate) <= endOfWeek
    );

    const completedActions = thisWeekActions.filter((a) => a.status === 'COMPLETED').length;
    const missedActions = thisWeekActions.filter((a) => a.status === 'MISSED').length;
    const plannedActions = thisWeekActions.length;

    // Identify strongest category
    const categoryStats: { [cat: string]: { total: number; completed: number } } = {};
    userGoals.forEach((g) => {
      const cat = g.category;
      if (!categoryStats[cat]) categoryStats[cat] = { total: 0, completed: 0 };
      g.actions.forEach((a) => {
        categoryStats[cat].total += 1;
        if (a.status === 'COMPLETED') categoryStats[cat].completed += 1;
      });
    });

    let strongestArea = 'Personal Growth';
    let highestRatio = -1;
    let areaNeedingAttention = 'Time Management';
    let lowestRatio = 2;

    Object.keys(categoryStats).forEach((cat) => {
      const stat = categoryStats[cat];
      if (stat.total > 0) {
        const ratio = stat.completed / stat.total;
        if (ratio > highestRatio) {
          highestRatio = ratio;
          strongestArea = cat;
        }
        if (ratio < lowestRatio) {
          lowestRatio = ratio;
          areaNeedingAttention = cat;
        }
      }
    });

    const existingReflection = await prisma.reflection.findFirst({
      where: {
        userId,
        weekStartDate: {
          gte: startOfWeek,
          lte: endOfWeek,
        },
      },
    });

    return res.status(200).json({
      summary: {
        weekRange: `${startOfWeek.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })} - ${endOfWeek.toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}`,
        goalsWorkedOn: userGoals.length,
        actionsCompleted: completedActions,
        actionsMissed: missedActions,
        plannedActions,
        overallProgressPercentage: plannedActions > 0 ? Math.round((completedActions / plannedActions) * 100) : 100,
        strongestArea,
        areaNeedingAttention,
        existingReflection,
      },
    });
  } catch (error) {
    console.error('Get weekly reflection summary error:', error);
    return res.status(500).json({ message: 'Failed to generate weekly summary' });
  }
};

export const createReflection = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;
    const { goalId, wentWell, difficulties, improvements, overallRating } = req.body;

    if (!wentWell || !difficulties || !improvements) {
      return res.status(400).json({ message: 'Went well, difficulties, and improvements fields are required' });
    }

    const now = new Date();
    const startOfWeek = new Date();
    startOfWeek.setDate(now.getDate() - now.getDay() + (now.getDay() === 0 ? -6 : 1));
    startOfWeek.setHours(0, 0, 0, 0);

    const reflection = await prisma.reflection.create({
      data: {
        userId: userId!,
        goalId: goalId || null,
        weekStartDate: startOfWeek,
        wentWell,
        difficulties,
        improvements,
        overallRating: overallRating ? parseInt(overallRating, 10) : 4,
      },
    });

    return res.status(201).json({ message: 'Weekly reflection recorded successfully', reflection });
  } catch (error) {
    console.error('Create reflection error:', error);
    return res.status(500).json({ message: 'Failed to submit weekly reflection' });
  }
};
