import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null || _apiClient.isAuthenticated;

  Future<bool> checkAuth() async {
    await _apiClient.init();
    if (!_apiClient.isAuthenticated) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _apiClient.get('/auth/me');
      _user = UserModel.fromJson(res['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      await _apiClient.clearToken();
      _user = null;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.post('/auth/login', {
        'email': email,
        'password': password,
      });

      await _apiClient.setToken(res['token']);
      _user = UserModel.fromJson(res['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name, String? mainObjective) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.post('/auth/register', {
        'email': email,
        'password': password,
        'name': name,
        'mainObjective': mainObjective,
      });

      await _apiClient.setToken(res['token']);
      _user = UserModel.fromJson(res['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeOnboarding(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiClient.post('/user/onboarding', data);
      _user = UserModel.fromJson(res['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(String name, String mainObjective) async {
    try {
      final res = await _apiClient.put('/user/profile', {
        'name': name,
        'mainObjective': mainObjective,
      });
      _user = UserModel.fromJson(res['user']);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiClient.clearToken();
    _user = null;
    notifyListeners();
  }
}
