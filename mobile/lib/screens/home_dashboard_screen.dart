import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/action_provider.dart';
import '../providers/analytics_provider.dart';
import '../widgets/consistency_card.dart';
import '../widgets/goal_card.dart';
import '../widgets/action_tile.dart';
import 'goals_list_screen.dart';
import 'todays_actions_screen.dart';
import 'calendar_schedule_screen.dart';
import 'progress_analytics_screen.dart';
import 'weekly_reflection_screen.dart';
import 'create_goal_screen.dart';
import 'goal_details_screen.dart';
import 'profile_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> with WidgetsBindingObserver {
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreStateAndFetchData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-fetch data silently on app resume without interrupting active UI screen state
      _refreshDashboardData();
    }
  }

  Future<void> _restoreStateAndFetchData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTab = prefs.getInt('last_nav_tab_index');
    if (savedTab != null && savedTab >= 0 && savedTab < 5) {
      setState(() => _currentNavIndex = savedTab);
    }
    _refreshDashboardData();
  }

  void _onTabSelected(int index) {
    setState(() => _currentNavIndex = index);
    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('last_nav_tab_index', index);
    });
  }

  Future<void> _refreshDashboardData() async {
    Provider.of<GoalProvider>(context, listen: false).fetchGoals();
    Provider.of<ActionProvider>(context, listen: false).fetchTodayActions();
    Provider.of<AnalyticsProvider>(context, listen: false).fetchAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> screens = [
      _buildDashboardView(context),
      const GoalsListScreen(),
      const TodaysActionsScreen(),
      const CalendarScheduleScreen(),
      const ProgressAnalyticsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentNavIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        onDestinationSelected: _onTabSelected,
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        indicatorColor: AppTheme.primaryTeal.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primaryTeal),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded, color: AppTheme.primaryTeal),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded, color: AppTheme.primaryTeal),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded, color: AppTheme.primaryTeal),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded, color: AppTheme.primaryTeal),
            label: 'Progress',
          ),
        ],
      ),
      floatingActionButton: _currentNavIndex == 0 || _currentNavIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateGoalScreen()),
                ).then((_) => _refreshDashboardData());
              },
              backgroundColor: AppTheme.primaryTeal,
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: Text(
                'New Goal',
                style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }

  Widget _buildDashboardView(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = Provider.of<AuthProvider>(context).user;
    final goalProvider = Provider.of<GoalProvider>(context);
    final actionProvider = Provider.of<ActionProvider>(context);
    final analyticsProvider = Provider.of<AnalyticsProvider>(context);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshDashboardData,
        color: AppTheme.primaryTeal,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Greeting & Profile Avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${user?.name ?? 'Alex'} 👋',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'What should I focus on today?',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      );
                    },
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppTheme.primaryTeal.withOpacity(0.2),
                      child: Text(
                        (user?.name ?? 'A')[0].toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Consistency Metric Banner
              if (analyticsProvider.analytics != null)
                ConsistencyCard(consistency: analyticsProvider.analytics!.consistency)
              else
                Container(
                  height: 100,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(color: AppTheme.primaryTeal),
                ),
              const SizedBox(height: 24),

              // Today's Focus Action Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Actions",
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _currentNavIndex = 2),
                    child: Text(
                      'View Schedule',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (actionProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal)),
                )
              else if (actionProvider.todayActions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.withOpacity(0.15)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: AppTheme.accentEmerald, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No remaining actions scheduled for today! Great pace.',
                          style: GoogleFonts.inter(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: actionProvider.todayActions.take(3).length,
                  itemBuilder: (context, index) {
                    final action = actionProvider.todayActions[index];
                    return ActionTile(
                      action: action,
                      onStatusChanged: (newStatus) {
                        actionProvider.updateActionStatus(action.id, newStatus).then((_) {
                          _refreshDashboardData();
                        });
                      },
                    );
                  },
                ),
              const SizedBox(height: 24),

              // Weekly Reflection Shortcut Widget
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryTeal.withOpacity(0.15),
                      AppTheme.secondaryViolet.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryTeal,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.rate_review_outlined, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Weekly Progress Reflection',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Review what went well and adjust your goals.',
                            style: GoogleFonts.inter(fontSize: 12, color: AppTheme.lightTextSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppTheme.primaryTeal),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const WeeklyReflectionScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Active Goals Summary Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Active Goals (${goalProvider.goals.length})',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _currentNavIndex = 1),
                    child: Text(
                      'See All',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (goalProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal)),
                )
              else if (goalProvider.goals.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(Icons.flag_outlined, size: 40, color: AppTheme.primaryTeal),
                      const SizedBox(height: 10),
                      Text(
                        'No goals created yet',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap + to add your first goal and milestones.',
                        style: GoogleFonts.inter(fontSize: 13, color: AppTheme.lightTextSecondary),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: goalProvider.goals.take(2).length,
                  itemBuilder: (context, index) {
                    final goal = goalProvider.goals[index];
                    return GoalCard(
                      goal: goal,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GoalDetailsScreen(goalId: goal.id),
                          ),
                        ).then((_) => _refreshDashboardData());
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }
}
