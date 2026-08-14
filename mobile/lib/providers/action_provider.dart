import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/action_model.dart';
import '../models/milestone_model.dart';

class ActionProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ActionModel> _todayActions = [];
  List<ActionModel> _calendarActions = [];
  List<MilestoneModel> _calendarMilestones = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ActionModel> get todayActions => _todayActions;
  List<ActionModel> get calendarActions => _calendarActions;
  List<MilestoneModel> get calendarMilestones => _calendarMilestones;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTodayActions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.get('/actions/today');
      _todayActions = (res['actions'] as List).map((a) => ActionModel.fromJson(a)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCalendarSchedule({DateTime? start, DateTime? end}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String query = '';
      if (start != null && end != null) {
        query = '?startDate=${start.toIso8601String()}&endDate=${end.toIso8601String()}';
      }
      final res = await _apiClient.get('/actions/calendar$query');
      _calendarActions = (res['actions'] as List).map((a) => ActionModel.fromJson(a)).toList();
      _calendarMilestones = (res['milestones'] as List).map((m) => MilestoneModel.fromJson(m)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAction(Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/actions', data);
      await fetchTodayActions();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createMilestone(Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/milestones', data);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateActionStatus(String actionId, String status) async {
    try {
      await _apiClient.patch('/actions/$actionId/status', {'status': status});
      await fetchTodayActions();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
