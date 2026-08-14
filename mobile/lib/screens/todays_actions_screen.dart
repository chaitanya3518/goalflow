import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/action_provider.dart';
import '../widgets/action_tile.dart';

class TodaysActionsScreen extends StatefulWidget {
  const TodaysActionsScreen({super.key});

  @override
  State<TodaysActionsScreen> createState() => _TodaysActionsScreenState();
}

class _TodaysActionsScreenState extends State<TodaysActionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ActionProvider>(context, listen: false).fetchTodayActions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final actionProvider = Provider.of<ActionProvider>(context);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Today's Routine & Focus", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(DateFormat('EEEE, MMMM d').format(today), style: GoogleFonts.inter(fontSize: 12, color: AppTheme.lightTextSecondary)),
          ],
        ),
      ),
      body: actionProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : actionProvider.todayActions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.task_alt_rounded, size: 56, color: AppTheme.accentEmerald),
                      const SizedBox(height: 16),
                      Text(
                        'All Clear for Today!',
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'You have completed or cleared all actions scheduled.',
                        style: GoogleFonts.inter(fontSize: 14, color: isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => actionProvider.fetchTodayActions(),
                  color: AppTheme.primaryTeal,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: actionProvider.todayActions.length,
                    itemBuilder: (context, index) {
                      final action = actionProvider.todayActions[index];
                      return ActionTile(
                        action: action,
                        onStatusChanged: (newStatus) {
                          actionProvider.updateActionStatus(action.id, newStatus);
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
