import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  static const String appName = 'GoalFlow';

  static String get apiBaseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:4000/api';
    }
    return 'http://localhost:4000/api';
  }

  static const List<String> categories = [
    'All',
    'Health',
    'Learning',
    'Career',
    'Personal',
    'Finance',
    'Relationships',
    'Productivity',
    'Custom',
  ];

  static const List<String> priorities = ['Low', 'Medium', 'High'];

  static const List<String> goalStatuses = [
    'All',
    'ON_TRACK',
    'AHEAD',
    'NEEDS_ATTENTION',
    'BEHIND',
    'COMPLETED',
    'PAUSED',
  ];

  static const List<String> actionStatuses = [
    'UPCOMING',
    'IN_PROGRESS',
    'COMPLETED',
    'MISSED',
    'SKIPPED',
  ];

  static const List<String> schedules = ['morning', 'afternoon', 'evening'];

  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}
