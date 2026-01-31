import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/api_service.dart';
import '../core/constants.dart';

class InventoryProvider extends ChangeNotifier {
  final _api = ApiService();
  
  List<Item> _items = [];
  List<Category> _categories = [];
  List<LowStockItem> _lowStock = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  bool _hasMore = true;

  // Getters
  List<Item> get items => _items;
  List<Category> get categories => _categories;
  List<LowStockItem> get lowStock => _lowStock;
  bool get isLoading => _isLoading;
  bool get loading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  // تحميل الأصناف
  Future<void> loadItems({String? search, bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _items = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      String url = '${ApiConstants.items}?page=$_page&pageSize=20';
      if (search != null && search.isNotEmpty) {
        url += '&search=$search';
      }

      final response = await _api.get(url);

      _isLoading = false;

      if (response['success'] == true && response['data'] != null) {
        final newItems = (response['data'] as List)
            .map((e) => Item.fromJson(e))
            .toList();
        
        _items.addAll(newItems);
        _hasMore = newItems.length >= 20;
        _page++;
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _isLoading = false;
      _error = 'فشل تحميل الأصناف: $e';
    }
    
    notifyListeners();
  }

  // تحميل الفئات
  Future<void> loadCategories() async {
    try {
      final response = await _api.get(ApiConstants.categories);

      if (response['success'] == true && response['data'] != null) {
        _categories = (response['data'] as List)
            .map((e) => Category.fromJson(e))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      _error = 'فشل تحميل الفئات: $e';
    }
  }

  // تحميل الأصناف الناقصة
  Future<void> loadLowStock() async {
    try {
      final response = await _api.get(ApiConstants.lowStock);

      if (response['success'] == true && response['data'] != null) {
        _lowStock = (response['data'] as List)
            .map((e) => LowStockItem.fromJson(e))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      _error = 'فشل تحميل الأصناف الناقصة: $e';
    }
  }

  // البحث
  Future<void> search(String query) async {
    await loadItems(search: query, refresh: true);
  }
}