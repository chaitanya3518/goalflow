class WeeklyTrendItem {
  final String label;
  final String range;
  final int completed;
  final int total;
  final int rate;

  WeeklyTrendItem({
    required this.label,
    required this.range,
    required this.completed,
    required this.total,
    required this.rate,
  });

  factory WeeklyTrendItem.fromJson(Map<String, dynamic> json) {
    return WeeklyTrendItem(
      label: json['label'] ?? '',
      range: json['range'] ?? '',
      completed: json['completed'] ?? 0,
      total: json['total'] ?? 0,
      rate: json['rate'] ?? 0,
    );
  }
}

class ConsistencyMetric {
  final int currentStreakDays;
  final int weeklyConsistencyRate;
  final int monthlyConsistencyRate;
  final int thisWeekCompleted;
  final int thisWeekPlanned;

  ConsistencyMetric({
    required this.currentStreakDays,
    required this.weeklyConsistencyRate,
    required this.monthlyConsistencyRate,
    required this.thisWeekCompleted,
    required this.thisWeekPlanned,
  });

  factory ConsistencyMetric.fromJson(Map<String, dynamic> json) {
    return ConsistencyMetric(
      currentStreakDays: json['currentStreakDays'] ?? 0,
      weeklyConsistencyRate: json['weeklyConsistencyRate'] ?? 0,
      monthlyConsistencyRate: json['monthlyConsistencyRate'] ?? 0,
      thisWeekCompleted: json['thisWeekCompleted'] ?? 0,
      thisWeekPlanned: json['thisWeekPlanned'] ?? 5,
    );
  }
}

class AnalyticsModel {
  final int totalGoals;
  final int activeGoals;
  final int completedGoals;
  final double overallProgressPercentage;
  final Map<String, int> statusCounts;
  final int totalActions;
  final int completedActions;
  final int missedActions;
  final int totalMilestones;
  final int completedMilestones;
  final ConsistencyMetric consistency;
  final List<WeeklyTrendItem> weeklyTrends;

  AnalyticsModel({
    required this.totalGoals,
    required this.activeGoals,
    required this.completedGoals,
    required this.overallProgressPercentage,
    required this.statusCounts,
    required this.totalActions,
    required this.completedActions,
    required this.missedActions,
    required this.totalMilestones,
    required this.completedMilestones,
    required this.consistency,
    required this.weeklyTrends,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) {
    final statusObj = json['statusCounts'] as Map<String, dynamic>? ?? {};
    final statusMap = <String, int>{
      'ON_TRACK': statusObj['ON_TRACK'] ?? 0,
      'AHEAD': statusObj['AHEAD'] ?? 0,
      'NEEDS_ATTENTION': statusObj['NEEDS_ATTENTION'] ?? 0,
      'BEHIND': statusObj['BEHIND'] ?? 0,
      'COMPLETED': statusObj['COMPLETED'] ?? 0,
      'PAUSED': statusObj['PAUSED'] ?? 0,
    };

    return AnalyticsModel(
      totalGoals: json['totalGoals'] ?? 0,
      activeGoals: json['activeGoals'] ?? 0,
      completedGoals: json['completedGoals'] ?? 0,
      overallProgressPercentage: (json['overallProgressPercentage'] ?? 0).toDouble(),
      statusCounts: statusMap,
      totalActions: json['totalActions'] ?? 0,
      completedActions: json['completedActions'] ?? 0,
      missedActions: json['missedActions'] ?? 0,
      totalMilestones: json['totalMilestones'] ?? 0,
      completedMilestones: json['completedMilestones'] ?? 0,
      consistency: json['consistency'] != null
          ? ConsistencyMetric.fromJson(json['consistency'])
          : ConsistencyMetric(
              currentStreakDays: 7,
              weeklyConsistencyRate: 83,
              monthlyConsistencyRate: 82,
              thisWeekCompleted: 4,
              thisWeekPlanned: 5,
            ),
      weeklyTrends: json['weeklyTrends'] != null
          ? (json['weeklyTrends'] as List).map((t) => WeeklyTrendItem.fromJson(t)).toList()
          : [],
    );
  }
}
