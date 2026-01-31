import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/reports_provider.dart';
import '../core/theme.dart';
import '../core/constants.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التقارير')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportCard(
            title: 'تقرير المبيعات',
            subtitle: 'عرض تفاصيل المبيعات حسب الفترة',
            icon: Icons.bar_chart,
            color: AppTheme.primary,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SalesReportScreen()),
            ),
          ),
          _ReportCard(
            title: 'تقرير الأرباح',
            subtitle: 'صافي الأرباح والخسائر',
            icon: Icons.trending_up,
            color: AppTheme.success,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfitReportScreen()),
            ),
          ),
          _ReportCard(
            title: 'تقرير المصروفات',
            subtitle: 'جميع المصروفات والنفقات',
            icon: Icons.money_off,
            color: AppTheme.error,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseReportScreen()),
            ),
          ),
          _ReportCard(
            title: 'تقرير العملاء',
            subtitle: 'أرصدة وحركات العملاء',
            icon: Icons.people,
            color: Colors.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomersReportScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ReportCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing:
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
        onTap: onTap,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// شاشة تقرير المبيعات
// ═══════════════════════════════════════════════════════════════
class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    context.read<ReportsProvider>().loadSalesReport(_fromDate, _toDate);
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
      locale: const Locale('ar'),
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'ar');
    final dateFmt = DateFormat('yyyy/MM/dd', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير المبيعات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _selectDateRange,
          ),
        ],
      ),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, _) {
          if (provider.salesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadReport,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final report = provider.salesReport;
          if (report == null) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // فترة التقرير
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.date_range, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        '${dateFmt.format(_fromDate)} - ${dateFmt.format(_toDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // إجمالي المبيعات
                _StatCard(
                  title: 'إجمالي المبيعات',
                  value:
                      '${fmt.format(report.totalSales)} ${AppConstants.currency}',
                  icon: Icons.attach_money,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 16),

                // تفاصيل الدفع
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'نقدي',
                        value: fmt.format(report.totalCash),
                        icon: Icons.money,
                        color: AppTheme.success,
                        small: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'بطاقة',
                        value: fmt.format(report.totalCard),
                        icon: Icons.credit_card,
                        color: Colors.purple,
                        small: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'آجل',
                        value: fmt.format(report.totalCredit),
                        icon: Icons.schedule,
                        color: AppTheme.warning,
                        small: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'عدد الفواتير',
                        value: '${report.invoicesCount}',
                        icon: Icons.receipt,
                        color: Colors.teal,
                        small: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // متوسط الفاتورة
                _StatCard(
                  title: 'متوسط الفاتورة',
                  value:
                      '${fmt.format(report.averageInvoice)} ${AppConstants.currency}',
                  icon: Icons.analytics,
                  color: Colors.indigo,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// شاشة تقرير الأرباح
// ═══════════════════════════════════════════════════════════════
class ProfitReportScreen extends StatefulWidget {
  const ProfitReportScreen({super.key});

  @override
  State<ProfitReportScreen> createState() => _ProfitReportScreenState();
}

class _ProfitReportScreenState extends State<ProfitReportScreen> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    context.read<ReportsProvider>().loadProfitReport(_fromDate, _toDate);
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
      locale: const Locale('ar'),
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'ar');
    final dateFmt = DateFormat('yyyy/MM/dd', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير الأرباح'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _selectDateRange,
          ),
        ],
      ),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, _) {
          if (provider.profitLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadReport,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final report = provider.profitReport;
          if (report == null) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // فترة التقرير
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.date_range, color: AppTheme.success),
                      const SizedBox(width: 8),
                      Text(
                        '${dateFmt.format(_fromDate)} - ${dateFmt.format(_toDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // صافي الربح
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: report.netProfit >= 0
                          ? [
                              AppTheme.success,
                              AppTheme.success.withOpacity(0.8)
                            ]
                          : [AppTheme.error, AppTheme.error.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'صافي الربح',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${fmt.format(report.netProfit)} ${AppConstants.currency}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'نسبة الربح: ${report.profitMargin.toStringAsFixed(1)}%',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // التفاصيل
                _StatCard(
                  title: 'إجمالي المبيعات',
                  value:
                      '${fmt.format(report.totalSales)} ${AppConstants.currency}',
                  icon: Icons.attach_money,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 12),

                _StatCard(
                  title: 'تكلفة البضاعة',
                  value:
                      '${fmt.format(report.totalCost)} ${AppConstants.currency}',
                  icon: Icons.inventory,
                  color: AppTheme.warning,
                ),
                const SizedBox(height: 12),

                _StatCard(
                  title: 'مجمل الربح',
                  value:
                      '${fmt.format(report.grossProfit)} ${AppConstants.currency}',
                  icon: Icons.trending_up,
                  color: Colors.teal,
                ),
                const SizedBox(height: 12),

                _StatCard(
                  title: 'المصروفات',
                  value:
                      '${fmt.format(report.totalExpenses)} ${AppConstants.currency}',
                  icon: Icons.money_off,
                  color: AppTheme.error,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// شاشة تقرير المصروفات
// ═══════════════════════════════════════════════════════════════
class ExpenseReportScreen extends StatefulWidget {
  const ExpenseReportScreen({super.key});

  @override
  State<ExpenseReportScreen> createState() => _ExpenseReportScreenState();
}

class _ExpenseReportScreenState extends State<ExpenseReportScreen> {
  DateTime _fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _toDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    context.read<ReportsProvider>().loadExpenseReport(_fromDate, _toDate);
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
      locale: const Locale('ar'),
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'ar');
    final dateFmt = DateFormat('yyyy/MM/dd', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير المصروفات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _selectDateRange,
          ),
        ],
      ),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, _) {
          if (provider.expenseLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadReport,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          final report = provider.expenseReport;
          if (report == null) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          return Column(
            children: [
              // الإجمالي
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.error, AppTheme.error.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'إجمالي المصروفات',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${fmt.format(report.total)} ${AppConstants.currency}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${dateFmt.format(_fromDate)} - ${dateFmt.format(_toDate)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // قائمة المصروفات
              Expanded(
                child: report.expenses.isEmpty
                    ? const Center(child: Text('لا توجد مصروفات'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: report.expenses.length,
                        itemBuilder: (context, index) {
                          final expense = report.expenses[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.error.withOpacity(0.1),
                                child: const Icon(Icons.money_off,
                                    color: AppTheme.error),
                              ),
                              title: Text(expense.description),
                              subtitle:
                                  Text(dateFmt.format(expense.expenseDate)),
                              trailing: Text(
                                '${fmt.format(expense.amount)} ${AppConstants.currency}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.error,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// شاشة تقرير العملاء
// ═══════════════════════════════════════════════════════════════
class CustomersReportScreen extends StatefulWidget {
  const CustomersReportScreen({super.key});

  @override
  State<CustomersReportScreen> createState() => _CustomersReportScreenState();
}

class _CustomersReportScreenState extends State<CustomersReportScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ReportsProvider>().loadCustomersReport();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'ar');

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقرير العملاء'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<ReportsProvider>().loadCustomersReport(),
          ),
        ],
      ),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, _) {
          if (provider.customersLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadCustomersReport(),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          if (provider.customersReport.isEmpty) {
            return const Center(child: Text('لا يوجد عملاء'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.customersReport.length,
            itemBuilder: (context, index) {
              final customer = provider.customersReport[index];
              final hasBalance = customer.balance > 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: hasBalance
                                ? AppTheme.warning.withOpacity(0.1)
                                : AppTheme.success.withOpacity(0.1),
                            child: Icon(
                              Icons.person,
                              color: hasBalance
                                  ? AppTheme.warning
                                  : AppTheme.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.customerName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                if (customer.phoneNumber.isNotEmpty)
                                  Text(
                                    customer.phoneNumber,
                                    style: TextStyle(
                                        color: Colors.grey[600], fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                          if (hasBalance)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.warning.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'عليه',
                                style: TextStyle(
                                  color: AppTheme.warning,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CustomerStat(
                            label: 'المشتريات',
                            value: fmt.format(customer.totalPurchases),
                          ),
                          _CustomerStat(
                            label: 'المدفوع',
                            value: fmt.format(customer.totalPaid),
                          ),
                          _CustomerStat(
                            label: 'الرصيد',
                            value: fmt.format(customer.balance),
                            isHighlighted: hasBalance,
                          ),
                          _CustomerStat(
                            label: 'الفواتير',
                            value: '${customer.invoicesCount}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CustomerStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;

  const _CustomerStat({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isHighlighted ? AppTheme.warning : null,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Widget مشترك لبطاقات الإحصائيات
// ═══════════════════════════════════════════════════════════════
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool small;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(small ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(small ? 8 : 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: small ? 20 : 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: small ? 12 : 14,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: small ? 14 : 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
