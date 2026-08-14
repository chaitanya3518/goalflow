import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/goal_provider.dart';
import '../providers/action_provider.dart';
import '../widgets/status_badge.dart';
import '../widgets/action_tile.dart';
import 'create_milestone_screen.dart';
import 'create_action_screen.dart';

class GoalDetailsScreen extends StatefulWidget {
  final String goalId;

  const GoalDetailsScreen({super.key, required this.goalId});

  @override
  State<GoalDetailsScreen> createState() => _GoalDetailsScreenState();
}

class _GoalDetailsScreenState extends State<GoalDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGoalDetails();
    });
  }

  void _loadGoalDetails() {
    Provider.of<GoalProvider>(context, listen: false).fetchGoalDetails(widget.goalId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goalProvider = Provider.of<GoalProvider>(context);
    final actionProvider = Provider.of<ActionProvider>(context);
    final goal = goalProvider.selectedGoal;

    if (goalProvider.isLoading || goal == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Goal Details', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'PAUSED') {
                await goalProvider.updateGoalStatus(goal.id, 'PAUSED');
              } else if (val == 'ON_TRACK') {
                await goalProvider.updateGoalStatus(goal.id, 'ON_TRACK');
              } else if (val == 'COMPLETED') {
                await goalProvider.updateGoalStatus(goal.id, 'COMPLETED');
              } else if (val == 'DELETE') {
                await goalProvider.deleteGoal(goal.id);
                if (mounted) Navigator.of(context).pop();
              }
              _loadGoalDetails();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: goal.status == 'PAUSED' ? 'ON_TRACK' : 'PAUSED',
                child: Text(goal.status == 'PAUSED' ? 'Resume Goal' : 'Pause Goal'),
              ),
              const PopupMenuItem(
                value: 'COMPLETED',
                child: Text('Mark Goal Completed'),
              ),
              const PopupMenuItem(
                value: 'DELETE',
                child: Text('Delete Goal', style: TextStyle(color: AppTheme.warmCoral)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                StatusBadge(status: goal.status),
              ],
            ),
            const SizedBox(height: 8),

            // Description / Why it matters
            Text(
              goal.description,
              style: GoogleFonts.inter(fontSize: 14, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
            ),
            const SizedBox(height: 20),

            // Progress Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Overall Progress', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                      Text(
                        '${goal.progressPercentage.toStringAsFixed(0)}%',
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (goal.progressPercentage / 100).clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.getStatusColor(goal.status)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Routine: ${goal.preferredTime} • ${goal.frequency}',
                          style: GoogleFonts.inter(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Target: ${DateFormat('MMM d, yyyy').format(goal.targetDate)}',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Milestones Hierarchy Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Milestones', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CreateMilestoneScreen(goalId: goal.id)),
                    ).then((_) => _loadGoalDetails());
                  },
                  icon: const Icon(Icons.add, size: 16, color: AppTheme.primaryTeal),
                  label: Text('Add Milestone', style: GoogleFonts.outfit(color: AppTheme.primaryTeal, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (goal.milestones.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Text('No milestones defined yet. Break down this goal into smaller milestones.', style: GoogleFonts.inter(fontSize: 13)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goal.milestones.length,
                itemBuilder: (context, index) {
                  final ms = goal.milestones[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ms.isCompleted ? AppTheme.accentEmerald.withOpacity(0.4) : Colors.grey.withOpacity(0.2)),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                      leading: Icon(
                        ms.isCompleted ? Icons.check_circle : Icons.outlined_flag_rounded,
                        color: ms.isCompleted ? AppTheme.accentEmerald : AppTheme.primaryTeal,
                      ),
                      title: Text(ms.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
                      subtitle: Text('Target: ${DateFormat('MMM d').format(ms.targetDate)}', style: GoogleFonts.inter(fontSize: 12)),
                      children: [
                        if (ms.actions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text('No actions under this milestone.', style: TextStyle(fontSize: 12)),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Column(
                              children: ms.actions.map((act) {
                                return ActionTile(
                                  action: act,
                                  onStatusChanged: (status) {
                                    actionProvider.updateActionStatus(act.id, status).then((_) => _loadGoalDetails());
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
                },
              ),
            const SizedBox(height: 24),

            // Actions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Actions & Tasks', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CreateActionScreen(goalId: goal.id, milestones: goal.milestones)),
                    ).then((_) => _loadGoalDetails());
                  },
                  icon: const Icon(Icons.add_task, size: 16, color: AppTheme.primaryTeal),
                  label: Text('Add Action', style: GoogleFonts.outfit(color: AppTheme.primaryTeal, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (goal.actions.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.15)),
                ),
                child: Text('No actionable tasks created yet.', style: GoogleFonts.inter(fontSize: 13)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goal.actions.length,
                itemBuilder: (context, index) {
                  final action = goal.actions[index];
                  return ActionTile(
                    action: action,
                    onStatusChanged: (status) {
                      actionProvider.updateActionStatus(action.id, status).then((_) => _loadGoalDetails());
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
