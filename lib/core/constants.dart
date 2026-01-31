class ApiConstants {
  static String baseUrl = 'https://store-api.example.com/api';

  static void updateBaseUrl({
    required String scheme,
    required String host,
    String? port,
  }) {
    final normalizedPort = (port ?? '').trim();
    final origin = normalizedPort.isEmpty
        ? '$scheme://$host'
        : '$scheme://$host:$normalizedPort';

    baseUrl = '$origin/api';
  }

  // Endpoints
  static const String login = '/auth/login';
  static const String dashboard = '/dashboard/summary';
  static const String sales = '/sales';
  static const String items = '/inventory/items';
  static const String categories = '/inventory/categories';
  static const String lowStock = '/inventory/low-stock';
  static const String profitReport = '/reports/profit';
  static const String expenseReport = '/reports/expenses';
  static const String customersReport = '/reports/customers';
  static const String dbSettings = '/settings/database';
  static const String testConnection = '/settings/test-connection';
  static const String servers = '/settings/servers';
  static const String databases = '/settings/databases';
}

class AppConstants {
  static const String appName = 'إدارة المتجر';
  static const String currency = 'ر.س';
  static const int pageSize = 20;
}
