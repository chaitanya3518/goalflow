import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/reflection_provider.dart';

class WeeklyReflectionScreen extends StatefulWidget {
  const WeeklyReflectionScreen({super.key});

  @override
  State<WeeklyReflectionScreen> createState() => _WeeklyReflectionScreenState();
}

class _WeeklyReflectionScreenState extends State<WeeklyReflectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _wentWellController = TextEditingController();
  final TextEditingController _difficultiesController = TextEditingController();
  final TextEditingController _improvementsController = TextEditingController();
  int _overallRating = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ReflectionProvider>(context, listen: false).fetchWeeklySummary();
    });
  }

  Future<void> _submitReflection() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<ReflectionProvider>(context, listen: false);

    final success = await provider.submitReflection({
      'wentWell': _wentWellController.text.trim(),
      'difficulties': _difficultiesController.text.trim(),
      'improvements': _improvementsController.text.trim(),
      'overallRating': _overallRating,
    });

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weekly reflection saved successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<ReflectionProvider>(context);
    final summary = provider.weeklySummary;

    return Scaffold(
      appBar: AppBar(
        title: Text('Weekly Reflection', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: provider.isLoading || summary == null
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Week Summary Banner
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryTeal.withOpacity(0.15),
                          AppTheme.secondaryViolet.withOpacity(0.15),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'This Week Overview',
                              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryTeal.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                summary.weekRange,
                                style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryTeal),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildSummaryMetric('Worked On', '${summary.goalsWorkedOn} Goals')),
                            Expanded(child: _buildSummaryMetric('Completed', '${summary.actionsCompleted} Actions')),
                            Expanded(child: _buildSummaryMetric('Score', '${summary.overallProgressPercentage}%')),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(color: Colors.grey.withOpacity(0.2)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: AppTheme.warningAmber, size: 18),
                            const SizedBox(width: 6),
                            Text('Strongest Area: ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                            Text(summary.strongestArea, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: AppTheme.warmCoral, size: 18),
                            const SizedBox(width: 6),
                            Text('Needs Attention: ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                            Text(summary.areaNeedingAttention, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.warmCoral)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Reflection Questionnaire Form
                  Text('Weekly Review & Reflection', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Reflect on your achievements and areas to tune for next week.', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.lightTextSecondary)),
                  const SizedBox(height: 20),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _wentWellController,
                          maxLines: 3,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please fill out what went well' : null,
                          decoration: const InputDecoration(
                            labelText: 'What went well this week?',
                            hintText: 'e.g. Hit a 7-day streak on Spanish flashcards and ran 7km smoothly.',
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _difficultiesController,
                          maxLines: 3,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please fill out difficulties' : null,
                          decoration: const InputDecoration(
                            labelText: 'What made things difficult?',
                            hintText: 'e.g. Late evening work meetings disrupted Thursday routine.',
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _improvementsController,
                          maxLines: 3,
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please fill out improvements' : null,
                          decoration: const InputDecoration(
                            labelText: 'What would you like to improve next week?',
                            hintText: 'e.g. Move evening sessions to 7:00 AM on busy work days.',
                          ),
                        ),
                        const SizedBox(height: 20),

                        Text('Overall Week Rating', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final rating = index + 1;
                            final isSelected = rating <= _overallRating;
                            return IconButton(
                              icon: Icon(
                                isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: AppTheme.warningAmber,
                                size: 32,
                              ),
                              onPressed: () => setState(() => _overallRating = rating),
                            );
                          }),
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _submitReflection,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          child: Text('Save Weekly Reflection', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }

  Widget _buildSummaryMetric(String title, String value) {
    return Column(
      children: [
        Text(title, style: GoogleFonts.inter(fontSize: 11, color: AppTheme.lightTextSecondary)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
