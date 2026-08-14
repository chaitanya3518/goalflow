import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Appearance', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text('Dark Mode', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
            subtitle: Text('Enable calm dark theme palette', style: GoogleFonts.inter(fontSize: 12)),
            value: themeProvider.isDarkMode,
            activeColor: AppTheme.primaryTeal,
            onChanged: (val) => themeProvider.toggleTheme(val),
          ),
          const Divider(height: 32),
          Text('Backend API Configuration', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
          const SizedBox(height: 8),
          ListTile(
            title: Text('API Server Endpoint', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
            subtitle: Text('http://localhost:4000/api', style: GoogleFonts.inter(fontSize: 12)),
            trailing: const Icon(Icons.check_circle, color: AppTheme.accentEmerald, size: 20),
          ),
          const Divider(height: 32),
          Text('About GoalFlow', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal)),
          const SizedBox(height: 8),
          ListTile(
            title: Text('Version', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
            subtitle: Text('GoalFlow v1.0.0 (Hackathon Edition)', style: GoogleFonts.inter(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
