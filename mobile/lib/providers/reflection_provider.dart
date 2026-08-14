import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/reflection_model.dart';

class ReflectionProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ReflectionModel> _reflections = [];
  WeeklySummaryModel? _weeklySummary;
  bool _isLoading = false;
  String? _errorMessage;

  List<ReflectionModel> get reflections => _reflections;
  WeeklySummaryModel? get weeklySummary => _weeklySummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchWeeklySummary() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.get('/reflections/weekly-summary');
      _weeklySummary = WeeklySummaryModel.fromJson(res['summary']);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReflections() async {
    try {
      final res = await _apiClient.get('/reflections');
      _reflections = (res['reflections'] as List).map((r) => ReflectionModel.fromJson(r)).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> submitReflection(Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/reflections', data);
      await fetchWeeklySummary();
      await fetchReflections();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
