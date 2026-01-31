import 'package:flutter/material.dart';
import '../models/sale.dart';
import '../services/api_service.dart';
import '../core/constants.dart';

class SalesProvider extends ChangeNotifier {
  final _api = ApiService();
  
  List<Sale> _sales = [];
  Sale? _selected;
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  // Getters
  List<Sale> get sales => _sales;
  Sale? get selected => _selected;
  bool get isLoading => _isLoading;
  bool get loading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  // تحميل المبيعات
  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _sales = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('${ApiConstants.sales}?page=$_page&pageSize=20');

      _isLoading = false;

      if (response['success'] == true && response['data'] != null) {
        final newSales = (response['data'] as List)
            .map((e) => Sale.fromJson(e))
            .toList();
        
        _sales.addAll(newSales);
        _hasMore = newSales.length >= 20;
        _page++;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _isLoading = false;
      _error = 'فشل تحميل المبيعات: $e';
    }
    
    notifyListeners();
  }

  // تحميل تفاصيل فاتورة
  Future<void> loadDetails(int saleId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('${ApiConstants.sales}/$saleId');

      _isLoading = false;

      if (response['success'] == true && response['data'] != null) {
        _selected = Sale.fromJson(response['data']);
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _isLoading = false;
      _error = 'فشل تحميل التفاصيل: $e';
    }
    
    notifyListeners();
  }

  // مسح الفاتورة المحددة
  void clearSelected() {
    _selected = null;
    notifyListeners();
  }
}