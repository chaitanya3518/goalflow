class ReflectionModel {
  final String id;
  final String userId;
  final String? goalId;
  final DateTime weekStartDate;
  final String wentWell;
  final String difficulties;
  final String improvements;
  final int overallRating;
  final String? goalTitle;

  ReflectionModel({
    required this.id,
    required this.userId,
    this.goalId,
    required this.weekStartDate,
    required this.wentWell,
    required this.difficulties,
    required this.improvements,
    required this.overallRating,
    this.goalTitle,
  });

  factory ReflectionModel.fromJson(Map<String, dynamic> json) {
    return ReflectionModel(
      id: json['id'],
      userId: json['userId'] ?? '',
      goalId: json['goalId'],
      weekStartDate: json['weekStartDate'] != null ? DateTime.parse(json['weekStartDate']) : DateTime.now(),
      wentWell: json['wentWell'] ?? '',
      difficulties: json['difficulties'] ?? '',
      improvements: json['improvements'] ?? '',
      overallRating: json['overallRating'] ?? 4,
      goalTitle: json['goal'] != null ? json['goal']['title'] : null,
    );
  }
}

class WeeklySummaryModel {
  final String weekRange;
  final int goalsWorkedOn;
  final int actionsCompleted;
  final int actionsMissed;
  final int plannedActions;
  final int overallProgressPercentage;
  final String strongestArea;
  final String areaNeedingAttention;
  final ReflectionModel? existingReflection;

  WeeklySummaryModel({
    required this.weekRange,
    required this.goalsWorkedOn,
    required this.actionsCompleted,
    required this.actionsMissed,
    required this.plannedActions,
    required this.overallProgressPercentage,
    required this.strongestArea,
    required this.areaNeedingAttention,
    this.existingReflection,
  });

  factory WeeklySummaryModel.fromJson(Map<String, dynamic> json) {
    return WeeklySummaryModel(
      weekRange: json['weekRange'] ?? 'This Week',
      goalsWorkedOn: json['goalsWorkedOn'] ?? 0,
      actionsCompleted: json['actionsCompleted'] ?? 0,
      actionsMissed: json['actionsMissed'] ?? 0,
      plannedActions: json['plannedActions'] ?? 0,
      overallProgressPercentage: json['overallProgressPercentage'] ?? 0,
      strongestArea: json['strongestArea'] ?? 'Consistency',
      areaNeedingAttention: json['areaNeedingAttention'] ?? 'Time Management',
      existingReflection: json['existingReflection'] != null
          ? ReflectionModel.fromJson(json['existingReflection'])
          : null,
    );
  }
}
