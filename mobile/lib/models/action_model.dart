class ActionModel {
  final String id;
  final String goalId;
  final String? milestoneId;
  final String title;
  final String? description;
  final DateTime dueDate;
  final String preferredTime;
  final int estimatedDurationMinutes;
  final String frequency;
  final String difficulty;
  final String priority;
  final String status; // UPCOMING, IN_PROGRESS, COMPLETED, MISSED, SKIPPED
  final DateTime? completedAt;
  final String? goalTitle;
  final String? milestoneTitle;

  ActionModel({
    required this.id,
    required this.goalId,
    this.milestoneId,
    required this.title,
    this.description,
    required this.dueDate,
    required this.preferredTime,
    required this.estimatedDurationMinutes,
    required this.frequency,
    required this.difficulty,
    required this.priority,
    required this.status,
    this.completedAt,
    this.goalTitle,
    this.milestoneTitle,
  });

  factory ActionModel.fromJson(Map<String, dynamic> json) {
    return ActionModel(
      id: json['id'],
      goalId: json['goalId'] ?? '',
      milestoneId: json['milestoneId'],
      title: json['title'],
      description: json['description'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : DateTime.now(),
      preferredTime: json['preferredTime'] ?? '08:00 PM',
      estimatedDurationMinutes: json['estimatedDurationMinutes'] ?? 30,
      frequency: json['frequency'] ?? 'Once',
      difficulty: json['difficulty'] ?? 'Medium',
      priority: json['priority'] ?? 'Medium',
      status: json['status'] ?? 'UPCOMING',
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      goalTitle: json['goal'] != null ? json['goal']['title'] : null,
      milestoneTitle: json['milestone'] != null ? json['milestone']['title'] : null,
    );
  }
}
