import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../core/constants.dart';

class SettingsProvider extends ChangeNotifier {
  final _api = ApiService();

  // إعدادات API
  String _apiHost = 'store-api.example.com';
  String _apiPort = '';

  // إعدادات قاعدة البيانات
  String _serverName = '.\\SQLEXPRESS';
  String _databaseName = 'bl';
  bool _useWindowsAuth = true;
  String _userName = '';
  String _password = '';

  // حالة الاتصال
  bool _isLoading = false;
  bool _isConnected = false;
  bool _isConfigured = false;
  String? _error;
  String? _statusMessage;

  // Getters
  String get apiHost => _apiHost;
  String get apiPort => _apiPort;
  String get apiUrl => _composeApiUrl(_apiHost, _apiPort);
  String get serverName => _serverName;
  String get databaseName => _databaseName;
  bool get useWindowsAuth => _useWindowsAuth;
  String get userName => _userName;
  String get password => _password;
  bool get isLoading => _isLoading;
  bool get isConnected => _isConnected;
  bool get isConfigured => _isConfigured;
  String? get error => _error;
  String? get statusMessage => _statusMessage;

  // ═══════════════════════════════════════════════════════════════
  // تحميل الإعدادات (الدالة التي يستدعيها settings_screen)
  // ═══════════════════════════════════════════════════════════════
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _apiHost =
          _sanitizeHost(prefs.getString('api_host') ?? 'store-api.example.com');
      _apiPort = (prefs.getString('api_port') ?? '').trim();

      _serverName = prefs.getString('server_name') ?? '.\\SQLEXPRESS';
      _databaseName = prefs.getString('database_name') ?? 'bl';
      _useWindowsAuth = prefs.getBool('use_windows_auth') ?? true;
      _userName = prefs.getString('user_name') ?? '';

      _updateBaseUrl();

      _isConfigured = prefs.containsKey('api_host');

      notifyListeners();
    } catch (e) {
      print('Error loading settings: $e');
      _error = 'فشل تحميل الإعدادات: $e';
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // تهيئة الإعدادات عند بدء التطبيق
  // ═══════════════════════════════════════════════════════════════
  Future<bool> initialize() async {
    try {
      await loadSettings();

      if (_isConfigured) {
        return await checkConnection();
      }

      return false;
    } catch (e) {
      print('Error initializing settings: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // التحقق من الاتصال
  // ═══════════════════════════════════════════════════════════════
  Future<bool> checkConnection() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _api.get('/settings/connection-info');

      _isLoading = false;
      _isConnected = response['success'] == true;

      if (response['data'] != null) {
        _serverName = response['data']['serverName'] ?? _serverName;
        _databaseName = response['data']['databaseName'] ?? _databaseName;
        _isConnected = response['data']['isConnected'] ?? false;
        _statusMessage = response['data']['statusMessage'];
      }

      notifyListeners();
      return _isConnected;
    } catch (e) {
      _isLoading = false;
      _isConnected = false;
      _error = 'فشل الاتصال بالخادم';
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // حفظ إعدادات API
  // ═══════════════════════════════════════════════════════════════
  Future<bool> saveApiSettings(String host, String port) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final sanitizedHost = _sanitizeHost(host);
      final sanitizedPort = port.trim();

      _apiHost = sanitizedHost;
      _apiPort = sanitizedPort;

      await prefs.setString('api_host', sanitizedHost);
      await prefs.setString('api_port', sanitizedPort);

      _updateBaseUrl();

      _isConfigured = true;
      notifyListeners();

      return true;
    } catch (e) {
      _error = 'فشل حفظ الإعدادات: $e';
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // اختبار اتصال API
  // ═══════════════════════════════════════════════════════════════
  Future<bool> testApiConnection(String host, String port) async {
    _isLoading = true;
    _error = null;
    _statusMessage = null;
    notifyListeners();

    try {
      final oldUrl = ApiConstants.baseUrl;
      ApiConstants.updateBaseUrl(
        scheme: _inferScheme(port),
        host: _sanitizeHost(host),
        port: _normalizePort(_inferScheme(port), port),
      );

      final response = await _api.get('/settings/connection-info');

      _isLoading = false;

      if (response['success'] == true) {
        _isConnected = true;
        _statusMessage = 'تم الاتصال بالخادم بنجاح';
        notifyListeners();
        return true;
      } else {
        ApiConstants.baseUrl = oldUrl;
        _isConnected = false;
        _error = response['message'] ?? 'فشل الاتصال';
        _statusMessage = _error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _isConnected = false;
      _error = 'لا يمكن الاتصال بالخادم: $e';
      _statusMessage = _error;
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // اختبار اتصال قاعدة البيانات (الدالة التي يستدعيها settings_screen)
  // ═══════════════════════════════════════════════════════════════
  Future<bool> testConnection({
    required String serverName,
    required String databaseName,
    required bool useWindowsAuth,
    String userName = '',
    String password = '',
  }) async {
    _isLoading = true;
    _error = null;
    _statusMessage = null;
    notifyListeners();

    try {
      final response = await _api.post('/settings/test-connection', {
        'serverName': serverName,
        'databaseName': databaseName,
        'useWindowsAuth': useWindowsAuth,
        'userName': userName,
        'password': password,
      });

      _isLoading = false;
      _isConnected = response['success'] == true;
      _statusMessage = response['message'] ??
          (_isConnected ? 'تم الاتصال بنجاح' : 'فشل الاتصال');

      if (!_isConnected) {
        _error = response['message'] ?? 'فشل الاتصال بقاعدة البيانات';
      }

      notifyListeners();
      return _isConnected;
    } catch (e) {
      _isLoading = false;
      _isConnected = false;
      _error = 'فشل اختبار الاتصال: $e';
      _statusMessage = _error;
      notifyListeners();
      return false;
    }
  }

  // Alias للتوافق
  Future<bool> testDatabaseConnection({
    required String serverName,
    required String databaseName,
    required bool useWindowsAuth,
    String userName = '',
    String password = '',
  }) async {
    return testConnection(
      serverName: serverName,
      databaseName: databaseName,
      useWindowsAuth: useWindowsAuth,
      userName: userName,
      password: password,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // حفظ إعدادات قاعدة البيانات
  // ═══════════════════════════════════════════════════════════════
  Future<bool> saveDatabaseSettings({
    required String serverName,
    required String databaseName,
    required bool useWindowsAuth,
    String userName = '',
    String password = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/settings/database', {
        'serverName': serverName,
        'databaseName': databaseName,
        'useWindowsAuth': useWindowsAuth,
        'userName': userName,
        'password': password,
      });

      _isLoading = false;

      if (response['success'] == true) {
        _serverName = serverName;
        _databaseName = databaseName;
        _useWindowsAuth = useWindowsAuth;
        _userName = userName;
        _password = password;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('server_name', serverName);
        await prefs.setString('database_name', databaseName);
        await prefs.setBool('use_windows_auth', useWindowsAuth);
        await prefs.setString('user_name', userName);

        _statusMessage = response['message'] ?? 'تم الحفظ بنجاح';
        _isConnected = true;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] ?? 'فشل حفظ الإعدادات';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'فشل حفظ الإعدادات: $e';
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // مسح الإعدادات
  // ═══════════════════════════════════════════════════════════════
  Future<void> clearSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _apiHost = 'store-api.example.com';
    _apiPort = '';

    _serverName = '.\\SQLEXPRESS';
    _databaseName = 'bl';
    _useWindowsAuth = true;
    _userName = '';
    _password = '';
    _isConfigured = false;
    _isConnected = false;

    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // مسح الأخطاء
  // ═══════════════════════════════════════════════════════════════
  void clearError() {
    _error = null;
    _statusMessage = null;
    notifyListeners();
  }

  String _sanitizeHost(String host) {
    final trimmed = host.trim();
    if (trimmed.startsWith('http://')) {
      return trimmed.substring(7);
    }
    if (trimmed.startsWith('https://')) {
      return trimmed.substring(8);
    }
    return trimmed;
  }

  String _composeApiUrl(String host, String port) {
    final scheme = _inferScheme(port);
    final normalizedPort = _normalizePort(scheme, port);
    final effectiveHost = _sanitizeHost(host);
    final origin = normalizedPort == null
        ? '$scheme://$effectiveHost'
        : '$scheme://$effectiveHost:$normalizedPort';
    return '$origin/api';
  }

  String _inferScheme(String port) {
    final trimmed = port.trim();
    if (trimmed.isEmpty || trimmed == '443') {
      return 'https';
    }
    return 'http';
  }

  String? _normalizePort(String scheme, String port) {
    final trimmed = port.trim();
    if (trimmed.isEmpty) return null;
    if ((scheme == 'https' && trimmed == '443') ||
        (scheme == 'http' && trimmed == '80')) {
      return null;
    }
    return trimmed;
  }

  void _updateBaseUrl({String? host, String? port}) {
    final effectiveHost = _sanitizeHost(host ?? _apiHost);
    final effectivePort = (port ?? _apiPort).trim();
    final scheme = _inferScheme(effectivePort);
    final normalizedPort = _normalizePort(scheme, effectivePort);

    ApiConstants.updateBaseUrl(
      scheme: scheme,
      host: effectiveHost,
      port: normalizedPort,
    );
  }
}
