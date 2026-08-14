import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/goal_model.dart';

class GoalProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<GoalModel> _goals = [];
  GoalModel? _selectedGoal;
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';

  List<GoalModel> get goals => _goals;
  GoalModel? get selectedGoal => _selectedGoal;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;

  void setFilterCategory(String category) {
    _selectedCategory = category;
    fetchGoals();
  }

  void setFilterStatus(String status) {
    _selectedStatus = status;
    fetchGoals();
  }

  Future<void> fetchGoals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String query = '?';
      if (_selectedCategory != 'All') query += 'category=$_selectedCategory&';
      if (_selectedStatus != 'All') query += 'status=$_selectedStatus';

      final res = await _apiClient.get('/goals$query');
      _goals = (res['goals'] as List).map((g) => GoalModel.fromJson(g)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchGoalDetails(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.get('/goals/$id');
      _selectedGoal = GoalModel.fromJson(res['goal']);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createGoal(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiClient.post('/goals', data);
      await fetchGoals();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateGoal(String id, Map<String, dynamic> data) async {
    try {
      await _apiClient.put('/goals/$id', data);
      await fetchGoalDetails(id);
      await fetchGoals();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateGoalStatus(String id, String status) async {
    try {
      await _apiClient.patch('/goals/$id/status', {'status': status});
      await fetchGoals();
      if (_selectedGoal != null && _selectedGoal!.id == id) {
        await fetchGoalDetails(id);
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteGoal(String id) async {
    try {
      await _apiClient.delete('/goals/$id');
      await fetchGoals();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
