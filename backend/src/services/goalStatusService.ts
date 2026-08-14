import { prisma } from '../utils/prisma';

export interface GoalStatusResult {
  status: 'ON_TRACK' | 'AHEAD' | 'NEEDS_ATTENTION' | 'BEHIND' | 'COMPLETED' | 'PAUSED';
  progressPercentage: number;
  completedActions: number;
  totalActions: number;
  plannedDueActions: number;
  missedActions: number;
}

export const recalculateGoalStatus = async (goalId: string): Promise<GoalStatusResult> => {
  const goal = await prisma.goal.findUnique({
    where: { id: goalId },
    include: { actions: true },
  });

  if (!goal) {
    throw new Error('Goal not found');
  }

  if (goal.status === 'PAUSED') {
    const totalActions = goal.actions.length;
    const completedActions = goal.actions.filter((a) => a.status === 'COMPLETED').length;
    const progressPercentage = totalActions > 0 ? (completedActions / totalActions) * 100 : 0;
    return {
      status: 'PAUSED',
      progressPercentage: Math.round(progressPercentage * 10) / 10,
      completedActions,
      totalActions,
      plannedDueActions: 0,
      missedActions: 0,
    };
  }

  const actions = goal.actions;
  const totalActions = actions.length;
  const completedActions = actions.filter((a) => a.status === 'COMPLETED').length;
  const missedActions = actions.filter((a) => a.status === 'MISSED').length;

  const now = new Date();
  const plannedDueActions = actions.filter((a) => new Date(a.dueDate) <= now).length;

  // Calculate percentage based on completed actions
  const progressPercentage = totalActions > 0 ? (completedActions / totalActions) * 100 : 0;

  // Check if all actions completed or reached 100%
  if (totalActions > 0 && completedActions === totalActions) {
    await prisma.goal.update({
      where: { id: goalId },
      data: { status: 'COMPLETED', progressPercentage: 100 },
    });
    return {
      status: 'COMPLETED',
      progressPercentage: 100,
      completedActions,
      totalActions,
      plannedDueActions,
      missedActions,
    };
  }

  // Calculate timeframe ratio
  const startTime = new Date(goal.startDate).getTime();
  const targetTime = new Date(goal.targetDate).getTime();
  const currentTime = now.getTime();
  
  const totalTimeDuration = Math.max(targetTime - startTime, 1);
  const timeElapsedRatio = Math.min(Math.max((currentTime - startTime) / totalTimeDuration, 0), 1);

  const expectedProgress = timeElapsedRatio * 100;
  const diff = progressPercentage - expectedProgress;

  let computedStatus: 'ON_TRACK' | 'AHEAD' | 'NEEDS_ATTENTION' | 'BEHIND' | 'COMPLETED' | 'PAUSED' = 'ON_TRACK';

  if (diff >= 15) {
    computedStatus = 'AHEAD';
  } else if (diff >= -5 && missedActions === 0) {
    computedStatus = 'ON_TRACK';
  } else if (diff >= -20 || missedActions === 1) {
    computedStatus = 'NEEDS_ATTENTION';
  } else {
    computedStatus = 'BEHIND';
  }

  const roundedProgress = Math.round(progressPercentage * 10) / 10;

  await prisma.goal.update({
    where: { id: goalId },
    data: {
      status: computedStatus,
      progressPercentage: roundedProgress,
    },
  });

  return {
    status: computedStatus,
    progressPercentage: roundedProgress,
    completedActions,
    totalActions,
    plannedDueActions,
    missedActions,
  };
};
