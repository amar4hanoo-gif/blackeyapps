import 'package:flutter/material.dart';
import '../models/dashboard.dart';
import '../services/api_service.dart';
import '../core/constants.dart';

class DashboardProvider extends ChangeNotifier {
  final _api = ApiService();
  
  DashboardData? _data;
  bool _isLoading = false;
  String? _error;

  // Getters
  DashboardData? get data => _data;
  bool get isLoading => _isLoading;
  bool get loading => _isLoading;
  String? get error => _error;

  // تحميل بيانات لوحة التحكم
  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get(ApiConstants.dashboard);

      _isLoading = false;

      if (response['success'] == true && response['data'] != null) {
        _data = DashboardData.fromJson(response['data']);
      } else {
        _error = response['message'] ?? 'فشل تحميل البيانات';
      }
    } catch (e) {
      _isLoading = false;
      _error = 'حدث خطأ: $e';
    }
    
    notifyListeners();
  }

  // تحديث البيانات
  Future<void> refresh() async {
    await load();
  }
}