import 'dart:convert';
import 'milestone_model.dart';
import 'action_model.dart';

class GoalModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String? customCategory;
  final String priority;
  final DateTime startDate;
  final DateTime targetDate;
  final String frequency;
  final List<String> preferredDays;
  final String preferredTime;
  final int targetDurationMinutes;
  final String status;
  final double progressPercentage;
  final List<MilestoneModel> milestones;
  final List<ActionModel> actions;

  GoalModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    this.customCategory,
    required this.priority,
    required this.startDate,
    required this.targetDate,
    required this.frequency,
    required this.preferredDays,
    required this.preferredTime,
    required this.targetDurationMinutes,
    required this.status,
    required this.progressPercentage,
    this.milestones = const [],
    this.actions = const [],
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    List<String> days = [];
    if (json['preferredDays'] != null) {
      if (json['preferredDays'] is String) {
        try {
          days = List<String>.from(jsonDecode(json['preferredDays']));
        } catch (_) {
          days = ['Monday', 'Wednesday', 'Friday'];
        }
      } else if (json['preferredDays'] is List) {
        days = List<String>.from(json['preferredDays']);
      }
    }

    return GoalModel(
      id: json['id'],
      userId: json['userId'] ?? '',
      title: json['title'],
      description: json['description'] ?? '',
      category: json['category'] ?? 'Personal',
      customCategory: json['customCategory'],
      priority: json['priority'] ?? 'Medium',
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : DateTime.now(),
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate']) : DateTime.now(),
      frequency: json['frequency'] ?? 'Weekly',
      preferredDays: days,
      preferredTime: json['preferredTime'] ?? '08:00 PM',
      targetDurationMinutes: json['targetDurationMinutes'] ?? 30,
      status: json['status'] ?? 'ON_TRACK',
      progressPercentage: (json['progressPercentage'] ?? 0).toDouble(),
      milestones: json['milestones'] != null
          ? (json['milestones'] as List).map((m) => MilestoneModel.fromJson(m)).toList()
          : [],
      actions: json['actions'] != null
          ? (json['actions'] as List).map((a) => ActionModel.fromJson(a)).toList()
          : [],
    );
  }
}
