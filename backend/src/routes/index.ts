import { Router } from 'express';
import { register, login, getMe } from '../controllers/authController';
import { updateProfile, completeOnboarding } from '../controllers/userController';
import {
  getGoals,
  getGoalById,
  createGoal,
  updateGoal,
  updateGoalStatus,
  deleteGoal,
} from '../controllers/goalController';
import {
  createMilestone,
  updateMilestone,
  deleteMilestone,
} from '../controllers/milestoneController';
import {
  getTodayActions,
  getCalendarActions,
  createAction,
  updateActionStatus,
  updateAction,
  deleteAction,
} from '../controllers/actionController';
import {
  getReflections,
  getWeeklyReflectionSummary,
  createReflection,
} from '../controllers/reflectionController';
import { getProgressAnalytics } from '../controllers/analyticsController';
import {
  getNotificationSettings,
  updateNotificationSettings,
} from '../controllers/notificationController';
import { authenticateToken } from '../middleware/auth';

const router = Router();

// Health Check
router.get('/health', (req, res) => {
  res.json({ status: 'ok', app: 'GoalFlow REST API', timestamp: new Date().toISOString() });
});

// Auth Routes (Public)
router.post('/auth/register', register);
router.post('/auth/login', login);

// Protected Routes
router.use(authenticateToken as any);

// User & Onboarding
router.get('/auth/me', getMe);
router.put('/user/profile', updateProfile);
router.post('/user/onboarding', completeOnboarding);

// Goals
router.get('/goals', getGoals);
router.get('/goals/:id', getGoalById);
router.post('/goals', createGoal);
router.put('/goals/:id', updateGoal);
router.patch('/goals/:id/status', updateGoalStatus);
router.delete('/goals/:id', deleteGoal);

// Milestones
router.post('/milestones', createMilestone);
router.put('/milestones/:id', updateMilestone);
router.delete('/milestones/:id', deleteMilestone);

// Actions & Schedule
router.get('/actions/today', getTodayActions);
router.get('/actions/calendar', getCalendarActions);
router.post('/actions', createAction);
router.patch('/actions/:id/status', updateActionStatus);
router.put('/actions/:id', updateAction);
router.delete('/actions/:id', deleteAction);

// Reflections
router.get('/reflections', getReflections);
router.get('/reflections/weekly-summary', getWeeklyReflectionSummary);
router.post('/reflections', createReflection);

// Analytics
router.get('/analytics/progress', getProgressAnalytics);

// Notifications
router.get('/notifications/settings', getNotificationSettings);
router.put('/notifications/settings', updateNotificationSettings);

export default router;
