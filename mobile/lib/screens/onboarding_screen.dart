import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'home_dashboard_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Form Fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _objectiveController = TextEditingController();
  final TextEditingController _goalTitleController = TextEditingController();

  String? _selectedSchedule;
  List<String> _selectedDays = [];
  String? _selectedFrequency;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user != null) {
        if (user.name.isNotEmpty && _nameController.text.isEmpty) {
          _nameController.text = user.name;
        }
        if (user.mainObjective != null && user.mainObjective!.isNotEmpty && _objectiveController.text.isEmpty) {
          _objectiveController.text = user.mainObjective!;
        }
      }
    });
  }

  void _nextPage() {
    if (_currentPage == 0) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your name before continuing.')),
        );
        return;
      }
    } else if (_currentPage == 1) {
      if (_objectiveController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your primary objective before continuing.')),
        );
        return;
      }
    } else if (_currentPage == 2) {
      if (_selectedSchedule == null || _selectedFrequency == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your preferred schedule and frequency before continuing.')),
        );
        return;
      }
    } else if (_currentPage == 3) {
      if (_goalTitleController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a goal title to get started.')),
        );
        return;
      }
    }

    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final enteredName = _nameController.text.trim();
    final enteredObjective = _objectiveController.text.trim();

    if (!authProvider.isAuthenticated) {
      // If user not authenticated, navigate to Register screen with the entered name and objective pre-filled
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => RegisterScreen(
            initialName: enteredName,
            initialObjective: enteredObjective,
          ),
        ),
      );
      return;
    }

    final finalName = enteredName.isNotEmpty
        ? enteredName
        : (authProvider.user?.name.isNotEmpty == true ? authProvider.user!.name : 'Alex Rivera');

    final success = await authProvider.completeOnboarding({
      'name': finalName,
      'mainObjective': enteredObjective.isNotEmpty ? enteredObjective : (authProvider.user?.mainObjective ?? ''),
      'preferredSchedule': _selectedSchedule ?? 'evening',
      'preferredDays': _selectedDays,
      'workingFrequency': _selectedFrequency ?? '4 times per week',
      'initialGoalTitle': _goalTitleController.text.trim(),
      'initialGoalCategory': _selectedCategory ?? 'Health',
    });

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
            children: [
              // Header Skip / Login Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bubble_chart_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'GoalFlow',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text(
                      'Log In',
                      style: GoogleFonts.outfit(
                        color: AppTheme.primaryTeal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Progress Bar
              Row(
                children: List.generate(
                  4,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? AppTheme.primaryTeal
                            : (isDark ? Colors.white12 : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Page View
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  children: [
                    _buildStep1Welcome(context),
                    _buildStep2Objective(context),
                    _buildStep3Routine(context),
                    _buildStep4Goal(context),
                  ],
                ),
              ),
              // Bottom Action Button
              ElevatedButton(
                onPressed: _nextPage,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                ),
                child: Text(
                  _currentPage == 3 ? 'Get Started' : 'Continue',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }

  Widget _buildStep1Welcome(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.rocket_launch_rounded, size: 48, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 20),
          Text(
            'Achieve What Matters\nWithout Burnout.',
            style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
          ),
          const SizedBox(height: 12),
          Text(
            'Define your high-level objective, break it down into daily routines, and track your consistency effortless.',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.lightTextSecondary),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'What is your name?',
              hintText: 'Enter your preferred name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStep2Objective(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'What do you want to achieve?',
            style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Define your primary objective for this month or season.',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.lightTextSecondary),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _objectiveController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Main Objective',
              hintText: 'e.g. Build physical endurance and master conversational Spanish',
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStep3Routine(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Personalize Your Schedule',
            style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'GoalFlow adapts to your peak focus hours and availability.',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.lightTextSecondary),
          ),
          const SizedBox(height: 20),
          Text('Preferred Time of Day', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: ['morning', 'afternoon', 'evening'].map((slot) {
              final isSelected = _selectedSchedule == slot;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSchedule = slot),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryTeal
                          : AppTheme.primaryTeal.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      slot[0].toUpperCase() + slot.substring(1),
                      style: GoogleFonts.outfit(
                        color: isSelected ? Colors.white : AppTheme.primaryTeal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Working Frequency', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedFrequency,
            hint: const Text('Select working frequency'),
            decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
            items: ['3 times per week', '4 times per week', '5 times per week', 'Daily']
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (val) => setState(() => _selectedFrequency = val),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStep4Goal(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Create Your First Goal',
            style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Let\'s kickstart your journey with a concrete initial goal.',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.lightTextSecondary),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _goalTitleController,
            decoration: const InputDecoration(
              labelText: 'Goal Title',
              hintText: 'e.g. Learn Conversational Spanish',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            hint: const Text('Select a category'),
            decoration: const InputDecoration(labelText: 'Category'),
            items: ['Health', 'Learning', 'Career', 'Personal', 'Finance', 'Productivity']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (val) => setState(() => _selectedCategory = val),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
