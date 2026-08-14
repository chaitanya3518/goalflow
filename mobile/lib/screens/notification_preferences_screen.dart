import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../core/api_client.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;

  bool _upcomingActions = true;
  bool _dueActions = true;
  bool _goalMilestones = true;
  bool _progressSummaries = true;
  bool _weeklyReflection = true;

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  Future<void> _fetchSettings() async {
    try {
      final res = await _apiClient.get('/notifications/settings');
      final s = res['notificationSetting'];
      if (mounted && s != null) {
        setState(() {
          _upcomingActions = s['upcomingActions'] ?? true;
          _dueActions = s['dueActions'] ?? true;
          _goalMilestones = s['goalMilestones'] ?? true;
          _progressSummaries = s['progressSummaries'] ?? true;
          _weeklyReflection = s['weeklyReflection'] ?? true;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateSettings() async {
    try {
      await _apiClient.put('/notifications/settings', {
        'upcomingActions': _upcomingActions,
        'dueActions': _dueActions,
        'goalMilestones': _goalMilestones,
        'progressSummaries': _progressSummaries,
        'weeklyReflection': _weeklyReflection,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification preferences saved on backend!')),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notification Preferences', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Backend Notification Architecture',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal),
                ),
                const SizedBox(height: 4),
                Text(
                  'Configure triggers and reminder frequencies managed directly by the backend REST API.',
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.lightTextSecondary),
                ),
                const SizedBox(height: 20),

                SwitchListTile(
                  title: Text('Upcoming Action Reminders', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                  subtitle: Text('Receive notifications 30 mins before scheduled action routines', style: GoogleFonts.inter(fontSize: 12)),
                  value: _upcomingActions,
                  activeColor: AppTheme.primaryTeal,
                  onChanged: (val) {
                    setState(() => _upcomingActions = val);
                    _updateSettings();
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: Text('Due Action Alerts', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                  subtitle: Text('Get notified when scheduled goal tasks are due', style: GoogleFonts.inter(fontSize: 12)),
                  value: _dueActions,
                  activeColor: AppTheme.primaryTeal,
                  onChanged: (val) {
                    setState(() => _dueActions = val);
                    _updateSettings();
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: Text('Milestone Target Reminders', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                  subtitle: Text('Alerts when goal milestones approach target date', style: GoogleFonts.inter(fontSize: 12)),
                  value: _goalMilestones,
                  activeColor: AppTheme.primaryTeal,
                  onChanged: (val) {
                    setState(() => _goalMilestones = val);
                    _updateSettings();
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: Text('Weekly Reflection Prompt', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                  subtitle: Text('Sunday evening prompt to complete your weekly progress review', style: GoogleFonts.inter(fontSize: 12)),
                  value: _weeklyReflection,
                  activeColor: AppTheme.primaryTeal,
                  onChanged: (val) {
                    setState(() => _weeklyReflection = val);
                    _updateSettings();
                  },
                ),
              ],
            ),
    );
  }
}
