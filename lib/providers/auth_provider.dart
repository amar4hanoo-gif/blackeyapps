import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../core/constants.dart';

class AuthProvider extends ChangeNotifier {
  final _api = ApiService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get loading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;

  // تسجيل الدخول
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post(ApiConstants.login, {
        'username': username,
        'password': password,
      });

      _isLoading = false;

      if (response['success'] == true && response['data'] != null) {
        _user = User.fromJson(response['data']);
        await _api.setToken(_user!.token);
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'فشل تسجيل الدخول';
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'حدث خطأ: $e';
      notifyListeners();
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _api.clearToken();
    _user = null;
    notifyListeners();
  }

  // التحقق من تسجيل الدخول
  Future<bool> checkAuth() async {
    final token = await _api.getToken();
    return token != null && token.isNotEmpty;
  }
}