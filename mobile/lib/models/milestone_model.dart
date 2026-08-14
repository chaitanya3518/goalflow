import 'action_model.dart';

class MilestoneModel {
  final String id;
  final String goalId;
  final String title;
  final String? description;
  final DateTime targetDate;
  final bool isCompleted;
  final List<ActionModel> actions;

  MilestoneModel({
    required this.id,
    required this.goalId,
    required this.title,
    this.description,
    required this.targetDate,
    required this.isCompleted,
    this.actions = const [],
  });

  factory MilestoneModel.fromJson(Map<String, dynamic> json) {
    return MilestoneModel(
      id: json['id'],
      goalId: json['goalId'] ?? '',
      title: json['title'],
      description: json['description'],
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate']) : DateTime.now(),
      isCompleted: json['isCompleted'] ?? false,
      actions: json['actions'] != null
          ? (json['actions'] as List).map((a) => ActionModel.fromJson(a)).toList()
          : [],
    );
  }
}
