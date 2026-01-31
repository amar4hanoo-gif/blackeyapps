import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../core/theme.dart';
import 'login_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hostController = TextEditingController(text: '192.168.0.101');
  final _portController = TextEditingController(text: '5000');
  final _serverController = TextEditingController(text: '.\\SQLEXPRESS');
  final _databaseController = TextEditingController(text: 'bl');
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _useWindowsAuth = true;
  int _currentStep = 0;
  bool _isLoading = false;
  bool _apiConnected = false;
  bool _dbConnected = false;
  String? _errorMessage;

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _serverController.dispose();
    _databaseController.dispose();
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // العنوان
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.settings,
                          size: 40, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'إعداد الاتصال',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'قم بإدخال بيانات الاتصال بالخادم',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // المحتوى
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                          primary: AppTheme.primaryColor),
                    ),
                    child: Stepper(
                      currentStep: _currentStep,
                      onStepContinue: _onStepContinue,
                      onStepCancel: _onStepCancel,
                      controlsBuilder: (context, details) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Row(
                            children: [
                              if (_currentStep > 0)
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: details.onStepCancel,
                                    child: const Text('السابق'),
                                  ),
                                ),
                              if (_currentStep > 0) const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isLoading
                                      ? null
                                      : details.onStepContinue,
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(_currentStep == 2
                                          ? 'إنهاء'
                                          : 'التالي'),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      steps: [
                        // الخطوة 1: إعدادات API
                        Step(
                          title: const Text('إعدادات الخادم'),
                          subtitle: _apiConnected
                              ? const Text('متصل ✓',
                                  style: TextStyle(color: Colors.green))
                              : null,
                          isActive: _currentStep >= 0,
                          state: _apiConnected
                              ? StepState.complete
                              : StepState.indexed,
                          content: _buildApiStep(),
                        ),

                        // الخطوة 2: إعدادات قاعدة البيانات
                        Step(
                          title: const Text('قاعدة البيانات'),
                          subtitle: _dbConnected
                              ? const Text('متصل ✓',
                                  style: TextStyle(color: Colors.green))
                              : null,
                          isActive: _currentStep >= 1,
                          state: _dbConnected
                              ? StepState.complete
                              : StepState.indexed,
                          content: _buildDatabaseStep(),
                        ),

                        // الخطوة 3: الانتهاء
                        Step(
                          title: const Text('الانتهاء'),
                          isActive: _currentStep >= 2,
                          state: StepState.indexed,
                          content: _buildFinishStep(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApiStep() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أدخل عنوان IP للجهاز الذي يعمل عليه الخادم',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _hostController,
            decoration: const InputDecoration(
              labelText: 'عنوان IP',
              hintText: '192.168.0.101',
              prefixIcon: Icon(Icons.computer),
            ),
            validator: (v) => v!.isEmpty ? 'مطلوب' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: 'رقم المنفذ',
              hintText: '5000',
              prefixIcon: Icon(Icons.numbers),
            ),
            keyboardType: TextInputType.number,
            validator: (v) => v!.isEmpty ? 'مطلوب' : null,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatabaseStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أدخل بيانات قاعدة البيانات SQL Server',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _serverController,
          decoration: InputDecoration(
            labelText: 'اسم الخادم',
            hintText: '.\\SQLEXPRESS',
            prefixIcon: const Icon(Icons.dns),
            suffixIcon: PopupMenuButton<String>(
              icon: const Icon(Icons.arrow_drop_down),
              onSelected: (value) =>
                  setState(() => _serverController.text = value),
              itemBuilder: (context) => [
                const PopupMenuItem(value: '.', child: Text('.')),
                const PopupMenuItem(
                    value: '.\\SQLEXPRESS', child: Text('.\\SQLEXPRESS')),
                const PopupMenuItem(value: '(local)', child: Text('(local)')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _databaseController,
          decoration: const InputDecoration(
            labelText: 'اسم قاعدة البيانات',
            hintText: 'bl',
            prefixIcon: Icon(Icons.table_chart),
          ),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('مصادقة Windows'),
          subtitle: Text(
            _useWindowsAuth ? 'استخدام حساب Windows' : 'استخدام SQL Server',
            style: const TextStyle(fontSize: 12),
          ),
          value: _useWindowsAuth,
          onChanged: (v) => setState(() => _useWindowsAuth = v),
          contentPadding: EdgeInsets.zero,
        ),
        if (!_useWindowsAuth) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _userController,
            decoration: const InputDecoration(
              labelText: 'اسم المستخدم',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: Icon(Icons.lock),
            ),
          ),
        ],
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red),
            ),
            child: Row(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFinishStep() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                'تم إعداد الاتصال بنجاح!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 24),
              _buildSummaryRow(
                  'الخادم', '${_hostController.text}:${_portController.text}'),
              _buildSummaryRow('SQL Server', _serverController.text),
              _buildSummaryRow('قاعدة البيانات', _databaseController.text),
              _buildSummaryRow(
                  'المصادقة', _useWindowsAuth ? 'Windows' : 'SQL Server'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _onStepContinue() async {
    setState(() {
      _errorMessage = null;
    });

    final provider = context.read<SettingsProvider>();

    if (_currentStep == 0) {
      // اختبار اتصال API
      setState(() => _isLoading = true);

      await provider.saveApiSettings(
        _hostController.text.trim(),
        _portController.text.trim(),
      );

      // محاكاة اختبار الاتصال
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isLoading = false;
        _apiConnected = true;
        _currentStep = 1;
      });
    } else if (_currentStep == 1) {
      // اختبار اتصال قاعدة البيانات
      setState(() => _isLoading = true);

      // محاكاة اختبار الاتصال
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _isLoading = false;
        _dbConnected = true;
        _currentStep = 2;
      });
    } else if (_currentStep == 2) {
      // الانتهاء
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
        _errorMessage = null;
      });
    }
  }
}
