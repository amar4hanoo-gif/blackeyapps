import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReportsProvider extends ChangeNotifier {
  final _api = ApiService();

  // تقرير المبيعات
  SalesReport? _salesReport;
  bool _salesLoading = false;

  // تقرير الأرباح
  ProfitReport? _profitReport;
  bool _profitLoading = false;

  // تقرير المصروفات
  ExpenseReport? _expenseReport;
  bool _expenseLoading = false;

  // تقرير العملاء
  List<CustomerReport> _customersReport = [];
  bool _customersLoading = false;

  String? _error;

  // Getters
  SalesReport? get salesReport => _salesReport;
  bool get salesLoading => _salesLoading;

  ProfitReport? get profitReport => _profitReport;
  bool get profitLoading => _profitLoading;

  ExpenseReport? get expenseReport => _expenseReport;
  bool get expenseLoading => _expenseLoading;

  List<CustomerReport> get customersReport => _customersReport;
  bool get customersLoading => _customersLoading;

  String? get error => _error;

  // تحميل تقرير المبيعات
  Future<void> loadSalesReport(DateTime from, DateTime to) async {
    _salesLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fromStr = from.toIso8601String().split('T')[0];
      final toStr = to.toIso8601String().split('T')[0];

      final response = await _api.get('/sales/report?from=$fromStr&to=$toStr');

      if (response['success'] == true && response['data'] != null) {
        _salesReport = SalesReport.fromJson(response['data']);
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = 'فشل تحميل التقرير: $e';
    }

    _salesLoading = false;
    notifyListeners();
  }

  // تحميل تقرير الأرباح
  Future<void> loadProfitReport(DateTime from, DateTime to) async {
    _profitLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fromStr = from.toIso8601String().split('T')[0];
      final toStr = to.toIso8601String().split('T')[0];

      final response = await _api.get('/reports/profit?from=$fromStr&to=$toStr');

      if (response['success'] == true && response['data'] != null) {
        _profitReport = ProfitReport.fromJson(response['data']);
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = 'فشل تحميل التقرير: $e';
    }

    _profitLoading = false;
    notifyListeners();
  }

  // تحميل تقرير المصروفات
  Future<void> loadExpenseReport(DateTime from, DateTime to) async {
    _expenseLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fromStr = from.toIso8601String().split('T')[0];
      final toStr = to.toIso8601String().split('T')[0];

      final response = await _api.get('/reports/expenses?from=$fromStr&to=$toStr');

      if (response['success'] == true && response['data'] != null) {
        _expenseReport = ExpenseReport.fromJson(response['data']);
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = 'فشل تحميل التقرير: $e';
    }

    _expenseLoading = false;
    notifyListeners();
  }

  // تحميل تقرير العملاء
  Future<void> loadCustomersReport() async {
    _customersLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/reports/customers');

      if (response['success'] == true && response['data'] != null) {
        _customersReport = (response['data'] as List)
            .map((e) => CustomerReport.fromJson(e))
            .toList();
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = 'فشل تحميل التقرير: $e';
    }

    _customersLoading = false;
    notifyListeners();
  }
}

// ═══════════════════════════════════════════════════════════════
// Models للتقارير
// ═══════════════════════════════════════════════════════════════

class SalesReport {
  final DateTime fromDate;
  final DateTime toDate;
  final double totalSales;
  final double totalCash;
  final double totalCard;
  final double totalCredit;
  final int invoicesCount;
  final double averageInvoice;

  SalesReport({
    required this.fromDate,
    required this.toDate,
    required this.totalSales,
    required this.totalCash,
    required this.totalCard,
    required this.totalCredit,
    required this.invoicesCount,
    required this.averageInvoice,
  });

  factory SalesReport.fromJson(Map<String, dynamic> json) {
    return SalesReport(
      fromDate: DateTime.tryParse(json['fromDate']?.toString() ?? '') ?? DateTime.now(),
      toDate: DateTime.tryParse(json['toDate']?.toString() ?? '') ?? DateTime.now(),
      totalSales: (json['totalSales'] ?? 0).toDouble(),
      totalCash: (json['totalCash'] ?? 0).toDouble(),
      totalCard: (json['totalCard'] ?? 0).toDouble(),
      totalCredit: (json['totalCredit'] ?? 0).toDouble(),
      invoicesCount: json['invoicesCount'] ?? 0,
      averageInvoice: (json['averageInvoice'] ?? 0).toDouble(),
    );
  }
}

class ProfitReport {
  final DateTime fromDate;
  final DateTime toDate;
  final double totalSales;
  final double totalCost;
  final double grossProfit;
  final double totalExpenses;
  final double netProfit;
  final double profitMargin;

  ProfitReport({
    required this.fromDate,
    required this.toDate,
    required this.totalSales,
    required this.totalCost,
    required this.grossProfit,
    required this.totalExpenses,
    required this.netProfit,
    required this.profitMargin,
  });

  factory ProfitReport.fromJson(Map<String, dynamic> json) {
    return ProfitReport(
      fromDate: DateTime.tryParse(json['fromDate']?.toString() ?? '') ?? DateTime.now(),
      toDate: DateTime.tryParse(json['toDate']?.toString() ?? '') ?? DateTime.now(),
      totalSales: (json['totalSales'] ?? 0).toDouble(),
      totalCost: (json['totalCost'] ?? 0).toDouble(),
      grossProfit: (json['grossProfit'] ?? 0).toDouble(),
      totalExpenses: (json['totalExpenses'] ?? 0).toDouble(),
      netProfit: (json['netProfit'] ?? 0).toDouble(),
      profitMargin: (json['profitMargin'] ?? 0).toDouble(),
    );
  }
}

class ExpenseReport {
  final double total;
  final List<ExpenseItem> expenses;

  ExpenseReport({
    required this.total,
    required this.expenses,
  });

  factory ExpenseReport.fromJson(Map<String, dynamic> json) {
    return ExpenseReport(
      total: (json['total'] ?? 0).toDouble(),
      expenses: (json['expenses'] as List?)
          ?.map((e) => ExpenseItem.fromJson(e))
          .toList() ?? [],
    );
  }
}

class ExpenseItem {
  final int expenseId;
  final String description;
  final double amount;
  final DateTime expenseDate;
  final String paymentMethod;

  ExpenseItem({
    required this.expenseId,
    required this.description,
    required this.amount,
    required this.expenseDate,
    required this.paymentMethod,
  });

  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      expenseId: json['expenseID'] ?? json['ExpenseID'] ?? 0,
      description: json['description'] ?? json['Description'] ?? '',
      amount: (json['amount'] ?? json['Amount'] ?? 0).toDouble(),
      expenseDate: DateTime.tryParse(
        json['expenseDate']?.toString() ?? json['ExpenseDate']?.toString() ?? ''
      ) ?? DateTime.now(),
      paymentMethod: json['paymentMethod'] ?? json['PaymentMethod'] ?? '',
    );
  }
}

class CustomerReport {
  final int customerId;
  final String customerName;
  final String phoneNumber;
  final double totalPurchases;
  final double totalPaid;
  final double balance;
  final int invoicesCount;

  CustomerReport({
    required this.customerId,
    required this.customerName,
    required this.phoneNumber,
    required this.totalPurchases,
    required this.totalPaid,
    required this.balance,
    required this.invoicesCount,
  });

  factory CustomerReport.fromJson(Map<String, dynamic> json) {
    return CustomerReport(
      customerId: json['customerID'] ?? json['CustomerID'] ?? 0,
      customerName: json['customerName'] ?? json['CustomerName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? json['PhoneNumber'] ?? '',
      totalPurchases: (json['totalPurchases'] ?? json['TotalPurchases'] ?? 0).toDouble(),
      totalPaid: (json['totalPaid'] ?? json['TotalPaid'] ?? 0).toDouble(),
      balance: (json['balance'] ?? json['Balance'] ?? 0).toDouble(),
      invoicesCount: json['invoicesCount'] ?? json['InvoicesCount'] ?? 0,
    );
  }
}