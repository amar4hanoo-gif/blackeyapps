class DashboardData {
  final double todaySales;
  final double todayProfit;
  final double todayExpenses;
  final double cashBalance;
  final int todayInvoicesCount;
  final int lowStockCount;
  final List<ChartData> salesChart;
  final List<TopProduct> topProducts;

  DashboardData({
    required this.todaySales,
    required this.todayProfit,
    required this.todayExpenses,
    required this.cashBalance,
    required this.todayInvoicesCount,
    required this.lowStockCount,
    required this.salesChart,
    required this.topProducts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      todaySales: (json['todaySales'] ?? 0).toDouble(),
      todayProfit: (json['todayProfit'] ?? 0).toDouble(),
      todayExpenses: (json['todayExpenses'] ?? 0).toDouble(),
      cashBalance: (json['cashBalance'] ?? 0).toDouble(),
      todayInvoicesCount: json['todayInvoicesCount'] ?? 0,
      lowStockCount: json['lowStockCount'] ?? 0,
      salesChart: (json['salesChart'] as List?)
          ?.map((e) => ChartData.fromJson(e))
          .toList() ?? [],
      topProducts: (json['topProducts'] as List?)
          ?.map((e) => TopProduct.fromJson(e))
          .toList() ?? [],
    );
  }
}

class ChartData {
  final String label;
  final double value;

  ChartData({required this.label, required this.value});

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      label: json['label']?.toString() ?? '',
      value: (json['value'] ?? 0).toDouble(),
    );
  }
}

class TopProduct {
  final String productName;
  final int quantity;
  final double total;

  TopProduct({
    required this.productName,
    required this.quantity,
    required this.total,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      productName: json['productName']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}