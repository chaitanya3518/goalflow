import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/milestone_model.dart';
import '../providers/action_provider.dart';

class CreateActionScreen extends StatefulWidget {
  final String goalId;
  final List<MilestoneModel> milestones;

  const CreateActionScreen({
    super.key,
    required this.goalId,
    required this.milestones,
  });

  @override
  State<CreateActionScreen> createState() => _CreateActionScreenState();
}

class _CreateActionScreenState extends State<CreateActionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _durationController = TextEditingController(text: '30');

  String? _selectedMilestoneId;
  DateTime _dueDate = DateTime.now();
  String _preferredTime = '08:00 PM';
  String _difficulty = 'Medium';
  String _priority = 'Medium';

  @override
  void initState() {
    super.initState();
    if (widget.milestones.isNotEmpty) {
      _selectedMilestoneId = widget.milestones.first.id;
    }
  }

  Future<void> _submitAction() async {
    if (!_formKey.currentState!.validate()) return;

    final actionProvider = Provider.of<ActionProvider>(context, listen: false);

    final success = await actionProvider.createAction({
      'goalId': widget.goalId,
      'milestoneId': _selectedMilestoneId,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'dueDate': _dueDate.toIso8601String(),
      'preferredTime': _preferredTime,
      'estimatedDurationMinutes': int.tryParse(_durationController.text.trim()) ?? 30,
      'difficulty': _difficulty,
      'priority': _priority,
    });

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action task created successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(actionProvider.errorMessage ?? 'Failed to create action')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Action Task', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter task title' : null,
                decoration: const InputDecoration(
                  labelText: 'Action Task Title *',
                  hintText: 'e.g. Practice Spanish flashcards for 20 mins',
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Add details or context for this action',
                ),
              ),
              const SizedBox(height: 16),

              if (widget.milestones.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  value: _selectedMilestoneId,
                  decoration: const InputDecoration(labelText: 'Associate with Milestone'),
                  items: widget.milestones
                      .map((m) => DropdownMenuItem(value: m.id, child: Text(m.title)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedMilestoneId = val),
                ),
                const SizedBox(height: 16),
              ],

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _dueDate,
                          firstDate: DateTime.now().subtract(const Duration(days: 7)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) setState(() => _dueDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurface : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event_outlined, color: AppTheme.primaryTeal),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Due Date', style: GoogleFonts.inter(fontSize: 10, color: AppTheme.lightTextSecondary)),
                                Text(
                                  DateFormat('MMM d, yyyy').format(_dueDate),
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Est. Mins',
                        hintText: '30',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _difficulty,
                      decoration: const InputDecoration(labelText: 'Difficulty'),
                      items: ['Easy', 'Medium', 'Hard']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (val) => setState(() => _difficulty = val!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: ['Low', 'Medium', 'High']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (val) => setState(() => _priority = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _submitAction,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: Text('Add Action Task', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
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
