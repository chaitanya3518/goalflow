import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding GoalFlow database with demo data...');

  // Delete existing data
  await prisma.action.deleteMany();
  await prisma.milestone.deleteMany();
  await prisma.reflection.deleteMany();
  await prisma.goal.deleteMany();
  await prisma.preference.deleteMany();
  await prisma.notificationSetting.deleteMany();
  await prisma.user.deleteMany();

  const passwordHash = await bcrypt.hash('password123', 10);

  // 1. Create Demo User
  const demoUser = await prisma.user.create({
    data: {
      email: 'demo@goalflow.app',
      passwordHash,
      name: 'Alex Rivera',
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      mainObjective: 'Achieve work-life alignment, master Spanish, and complete my first half-marathon.',
      onboardingCompleted: true,
      preference: {
        create: {
          preferredSchedule: 'evening',
          preferredDays: JSON.stringify(['Monday', 'Wednesday', 'Friday', 'Sunday']),
          workingFrequency: '4 times per week',
          personalConstraints: 'Busy with work until 6:00 PM on weekdays.',
          progressStyle: 'percentage',
          weeklyTargetActions: 6,
        },
      },
      notificationSetting: {
        create: {
          upcomingActions: true,
          dueActions: true,
          goalMilestones: true,
          progressSummaries: true,
          weeklyReflection: true,
          preferredTime: '08:00 AM',
        },
      },
    },
  });

  const now = new Date();

  // 2. Goal 1: Learn Conversational Spanish
  const targetDateSpanish = new Date();
  targetDateSpanish.setDate(now.getDate() + 60);

  const goalSpanish = await prisma.goal.create({
    data: {
      userId: demoUser.id,
      title: 'Learn Conversational Spanish',
      description: 'Master 1,000 core vocabulary words and build fluency for daily conversational speech.',
      category: 'Learning',
      priority: 'High',
      startDate: new Date(now.getTime() - 20 * 24 * 60 * 60 * 1000),
      targetDate: targetDateSpanish,
      frequency: '4 days / week',
      preferredDays: JSON.stringify(['Monday', 'Wednesday', 'Friday', 'Sunday']),
      preferredTime: '08:00 PM',
      targetDurationMinutes: 30,
      status: 'ON_TRACK',
      progressPercentage: 65.0,
    },
  });

  const ms1Spanish = await prisma.milestone.create({
    data: {
      goalId: goalSpanish.id,
      title: 'Build Core Vocabulary & Essentials',
      description: 'Learn top 500 words, basic greetings, and present tense verbs.',
      targetDate: new Date(now.getTime() - 5 * 24 * 60 * 60 * 1000),
      isCompleted: true,
    },
  });

  const ms2Spanish = await prisma.milestone.create({
    data: {
      goalId: goalSpanish.id,
      title: 'Conversational Drills & Exercises',
      description: 'Practice speaking with audio lessons and complete 3 dialogue scenarios.',
      targetDate: new Date(now.getTime() + 15 * 24 * 60 * 60 * 1000),
      isCompleted: false,
    },
  });

  // Actions for Spanish
  await prisma.action.createMany({
    data: [
      {
        goalId: goalSpanish.id,
        milestoneId: ms1Spanish.id,
        title: 'Learn 20 Vocabulary Flashcards',
        description: 'Review morning Anki deck on food and travel words.',
        dueDate: new Date(now.getTime() - 10 * 24 * 60 * 60 * 1000),
        preferredTime: '08:00 PM',
        estimatedDurationMinutes: 20,
        status: 'COMPLETED',
        completedAt: new Date(now.getTime() - 10 * 24 * 60 * 60 * 1000),
      },
      {
        goalId: goalSpanish.id,
        milestoneId: ms1Spanish.id,
        title: 'Complete Grammar Lesson 4 (Present Tense)',
        description: 'Understand regular verb conjugations -ar, -er, -ir.',
        dueDate: new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000),
        preferredTime: '08:00 PM',
        estimatedDurationMinutes: 30,
        status: 'COMPLETED',
        completedAt: new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000),
      },
      {
        goalId: goalSpanish.id,
        milestoneId: ms2Spanish.id,
        title: 'Listen to 15-min Spanish Podcast',
        description: 'Focus on listening comprehension without subtitles.',
        dueDate: now,
        preferredTime: '08:00 PM',
        estimatedDurationMinutes: 20,
        status: 'UPCOMING',
      },
      {
        goalId: goalSpanish.id,
        milestoneId: ms2Spanish.id,
        title: 'Practice 20-min Speaking Drill',
        description: 'Record yourself describing your daily routine in Spanish.',
        dueDate: new Date(now.getTime() + 2 * 24 * 60 * 60 * 1000),
        preferredTime: '08:00 PM',
        estimatedDurationMinutes: 20,
        status: 'UPCOMING',
      },
    ],
  });

  // 3. Goal 2: Run Half Marathon (21k)
  const targetDateFitness = new Date();
  targetDateFitness.setDate(now.getDate() + 90);

  const goalFitness = await prisma.goal.create({
    data: {
      userId: demoUser.id,
      title: 'Run Half-Marathon (21 km)',
      description: 'Follow structured 12-week endurance running plan to finish half-marathon under 2 hours.',
      category: 'Health',
      priority: 'High',
      startDate: new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000),
      targetDate: targetDateFitness,
      frequency: '3 days / week',
      preferredDays: JSON.stringify(['Tuesday', 'Thursday', 'Saturday']),
      preferredTime: '07:00 AM',
      targetDurationMinutes: 45,
      status: 'AHEAD',
      progressPercentage: 42.0,
    },
  });

  const ms1Fitness = await prisma.milestone.create({
    data: {
      goalId: goalFitness.id,
      title: 'Base Endurance: 10 km Continuous Run',
      description: 'Build cardiovascular stamina without stopping.',
      targetDate: new Date(now.getTime() - 2 * 24 * 60 * 60 * 1000),
      isCompleted: true,
    },
  });

  await prisma.action.createMany({
    data: [
      {
        goalId: goalFitness.id,
        milestoneId: ms1Fitness.id,
        title: '7 km Steady Pace Run',
        description: 'Maintain target zone 3 heart rate.',
        dueDate: new Date(now.getTime() - 3 * 24 * 60 * 60 * 1000),
        preferredTime: '07:00 AM',
        estimatedDurationMinutes: 40,
        status: 'COMPLETED',
        completedAt: new Date(now.getTime() - 3 * 24 * 60 * 60 * 1000),
      },
      {
        goalId: goalFitness.id,
        milestoneId: ms1Fitness.id,
        title: '5 km Tempo Interval Session',
        description: 'Warm-up 1km, 3km fast pace, 1km cool-down.',
        dueDate: now,
        preferredTime: '07:00 AM',
        estimatedDurationMinutes: 30,
        status: 'UPCOMING',
      },
    ],
  });

  // 4. Goal 3: Complete Mobile App Architecture Course
  const goalCareer = await prisma.goal.create({
    data: {
      userId: demoUser.id,
      title: 'Master Flutter & System Architecture',
      description: 'Complete clean architecture modules, state management patterns, and CI/CD pipelines.',
      category: 'Career',
      priority: 'Medium',
      startDate: new Date(now.getTime() - 15 * 24 * 60 * 60 * 1000),
      targetDate: new Date(now.getTime() + 45 * 24 * 60 * 60 * 1000),
      frequency: '3 days / week',
      preferredDays: JSON.stringify(['Monday', 'Wednesday', 'Saturday']),
      preferredTime: '06:00 PM',
      targetDurationMinutes: 60,
      status: 'ON_TRACK',
      progressPercentage: 35.0,
    },
  });

  // 5. Create Sample Reflection
  await prisma.reflection.create({
    data: {
      userId: demoUser.id,
      goalId: goalSpanish.id,
      weekStartDate: new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000),
      wentWell: 'Stayed consistent with flashcards every evening and hit a 7-day streak.',
      difficulties: 'Felt tired on Thursday evening due to late work meeting.',
      improvements: 'Will shift Thursday practice to Friday morning to protect energy levels.',
      overallRating: 5,
    },
  });

  console.log('✅ Seeding completed successfully!');
}

main()
  .catch((e) => {
    console.error('❌ Seeding error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
