import 'dart:convert';

class UserPreference {
  final String preferredSchedule;
  final List<String> preferredDays;
  final String workingFrequency;
  final String? personalConstraints;
  final String progressStyle;
  final int weeklyTargetActions;

  UserPreference({
    required this.preferredSchedule,
    required this.preferredDays,
    required this.workingFrequency,
    this.personalConstraints,
    required this.progressStyle,
    required this.weeklyTargetActions,
  });

  factory UserPreference.fromJson(Map<String, dynamic> json) {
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
    return UserPreference(
      preferredSchedule: json['preferredSchedule'] ?? 'evening',
      preferredDays: days.isEmpty ? ['Monday', 'Wednesday', 'Friday'] : days,
      workingFrequency: json['workingFrequency'] ?? '4 times per week',
      personalConstraints: json['personalConstraints'],
      progressStyle: json['progressStyle'] ?? 'percentage',
      weeklyTargetActions: json['weeklyTargetActions'] ?? 5,
    );
  }
}

class NotificationSetting {
  final bool upcomingActions;
  final bool dueActions;
  final bool goalMilestones;
  final bool progressSummaries;
  final bool weeklyReflection;
  final String preferredTime;

  NotificationSetting({
    required this.upcomingActions,
    required this.dueActions,
    required this.goalMilestones,
    required this.progressSummaries,
    required this.weeklyReflection,
    required this.preferredTime,
  });

  factory NotificationSetting.fromJson(Map<String, dynamic> json) {
    return NotificationSetting(
      upcomingActions: json['upcomingActions'] ?? true,
      dueActions: json['dueActions'] ?? true,
      goalMilestones: json['goalMilestones'] ?? true,
      progressSummaries: json['progressSummaries'] ?? true,
      weeklyReflection: json['weeklyReflection'] ?? true,
      preferredTime: json['preferredTime'] ?? '08:00 AM',
    );
  }
}

class UserModel {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String? mainObjective;
  final bool onboardingCompleted;
  final UserPreference? preference;
  final NotificationSetting? notificationSetting;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.mainObjective,
    required this.onboardingCompleted,
    this.preference,
    this.notificationSetting,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      avatarUrl: json['avatarUrl'],
      mainObjective: json['mainObjective'],
      onboardingCompleted: json['onboardingCompleted'] ?? false,
      preference: json['preference'] != null ? UserPreference.fromJson(json['preference']) : null,
      notificationSetting: json['notificationSetting'] != null
          ? NotificationSetting.fromJson(json['notificationSetting'])
          : null,
    );
  }
}
