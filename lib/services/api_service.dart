import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  final _storage = const FlutterSecureStorage();
  String? _token;

  Future<void> setToken(String token) async {
    _token = token;
    await _storage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    _token ??= await _storage.read(key: 'auth_token');
    return _token;
  }

  Future<void> clearToken() async {
    _token = null;
    await _storage.delete(key: 'auth_token');
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  // GET Request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      await getToken();
      
      final url = '${ApiConstants.baseUrl}$endpoint';
      print('🌐 GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(const Duration(seconds: 30));

      print('✅ Status: ${response.statusCode}');
      return _handleResponse(response);
    } on SocketException catch (e) {
      print('❌ SocketException: $e');
      return {
        'success': false,
        'message': 'لا يمكن الاتصال بالخادم. تأكد من:\n1. تشغيل الـ API\n2. الاتصال بنفس الشبكة',
      };
    } on http.ClientException catch (e) {
      print('❌ ClientException: $e');
      return {
        'success': false,
        'message': 'خطأ في الاتصال: $e',
      };
    } catch (e) {
      print('❌ Error: $e');
      return {
        'success': false,
        'message': 'خطأ غير متوقع: $e',
      };
    }
  }

  // POST Request
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final url = '${ApiConstants.baseUrl}$endpoint';
      print('🌐 POST: $url');
      print('📦 Body: $body');
      
      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      print('✅ Status: ${response.statusCode}');
      print('📩 Response: ${response.body}');
      
      return _handleResponse(response);
    } on SocketException catch (e) {
      print('❌ SocketException: $e');
      return {
        'success': false,
        'message': 'لا يمكن الاتصال بالخادم.\n\nتأكد من:\n• تشغيل الـ API على الكمبيوتر\n• أن الهاتف والكمبيوتر على نفس الشبكة\n• فتح المنفذ 5000 في جدار الحماية',
      };
    } on http.ClientException catch (e) {
      print('❌ ClientException: $e');
      return {
        'success': false,
        'message': 'خطأ في الاتصال: $e',
      };
    } catch (e) {
      print('❌ Error: $e');
      return {
        'success': false,
        'message': 'خطأ: $e',
      };
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 401) {
        clearToken();
        return {
          'success': false,
          'message': 'انتهت صلاحية الجلسة',
        };
      }
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      }
      
      return {
        'success': false,
        'message': data['message'] ?? 'خطأ: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'خطأ في معالجة البيانات',
      };
    }
  }
}