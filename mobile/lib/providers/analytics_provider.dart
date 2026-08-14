import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/analytics_model.dart';

class AnalyticsProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  AnalyticsModel? _analytics;
  bool _isLoading = false;
  String? _errorMessage;

  AnalyticsModel? get analytics => _analytics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAnalytics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.get('/analytics/progress');
      _analytics = AnalyticsModel.fromJson(res['summary']);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }
}
