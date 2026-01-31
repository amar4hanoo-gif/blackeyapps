import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../core/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  final _serverController = TextEditingController();
  final _databaseController = TextEditingController();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _useWindowsAuth = true;
  bool _isLoading = false;
  String? _statusMessage;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() async {
    final provider = context.read<SettingsProvider>();
    await provider.loadSettings();

    setState(() {
      _hostController.text = provider.apiHost;
      _portController.text = provider.apiPort;
      _serverController.text = provider.serverName;
      _databaseController.text = provider.databaseName;
      _useWindowsAuth = provider.useWindowsAuth;
      _userController.text = provider.userName;
    });
  }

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
      appBar: AppBar(
        title: const Text('الإعدادات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // إعدادات الخادم (API)
            _buildApiSettingsCard(),
            const SizedBox(height: 16),
            // إعدادات قاعدة البيانات
            _buildDatabaseSettingsCard(),
            const SizedBox(height: 16),
            // معلومات التطبيق
            _buildAboutCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildApiSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.cloud, color: AppTheme.primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  'إعدادات الخادم (API)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'عنوان IP الخادم',
                hintText: '192.168.0.101',
                prefixIcon: Icon(Icons.computer),
              ),
              keyboardType: TextInputType.text,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'رقم المنفذ',
                hintText: '5000',
                prefixIcon: Icon(Icons.numbers),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.link, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'http://${_hostController.text}:${_portController.text}/api',
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveApiSettings,
                icon: const Icon(Icons.save),
                label: const Text('حفظ إعدادات API'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatabaseSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.storage, color: Colors.orange),
                ),
                const SizedBox(width: 12),
                const Text(
                  'إعدادات قاعدة البيانات',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            TextField(
              controller: _serverController,
              decoration: InputDecoration(
                labelText: 'اسم الخادم',
                hintText: '.\\SQLEXPRESS',
                prefixIcon: const Icon(Icons.dns),
                suffixIcon: PopupMenuButton<String>(
                  icon: const Icon(Icons.arrow_drop_down),
                  onSelected: (value) {
                    setState(() {
                      _serverController.text = value;
                    });
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: '.', child: Text('.')),
                    const PopupMenuItem(
                        value: '.\\SQLEXPRESS', child: Text('.\\SQLEXPRESS')),
                    const PopupMenuItem(
                        value: '(local)', child: Text('(local)')),
                    const PopupMenuItem(
                        value: 'localhost', child: Text('localhost')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _databaseController,
              decoration: const InputDecoration(
                labelText: 'اسم قاعدة البيانات',
                hintText: 'bl',
                prefixIcon: Icon(Icons.table_chart),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: const Text('مصادقة Windows'),
                subtitle: Text(
                  _useWindowsAuth
                      ? 'استخدام حساب Windows الحالي'
                      : 'استخدام اسم مستخدم وكلمة مرور SQL',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                value: _useWindowsAuth,
                onChanged: (value) {
                  setState(() {
                    _useWindowsAuth = value;
                  });
                },
              ),
            ),
            if (!_useWindowsAuth) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _userController,
                decoration: const InputDecoration(
                  labelText: 'اسم المستخدم',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_statusMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: _isConnected
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isConnected ? Colors.green : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isConnected ? Icons.check_circle : Icons.error,
                      color: _isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: _isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _testConnection,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: const Text('اختبار'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveDatabaseSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('حفظ'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.info, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                const Text(
                  'معلومات التطبيق',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow('اسم التطبيق', 'إدارة المتجر'),
            _buildInfoRow('الإصدار', '1.0.0'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _saveApiSettings() async {
    final provider = context.read<SettingsProvider>();
    await provider.saveApiSettings(
      _hostController.text.trim(),
      _portController.text.trim(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ إعدادات API'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _testConnection() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final provider = context.read<SettingsProvider>();

    final success = await provider.testConnection(
      serverName: _serverController.text.trim(),
      databaseName: _databaseController.text.trim(),
      useWindowsAuth: _useWindowsAuth,
      userName: _userController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _isLoading = false;
      _isConnected = success;
      _statusMessage = provider.statusMessage ??
          (success ? 'تم الاتصال بنجاح' : 'فشل الاتصال');
    });
  }

  void _saveDatabaseSettings() async {
    setState(() {
      _isLoading = true;
    });

    final provider = context.read<SettingsProvider>();

    final success = await provider.saveDatabaseSettings(
      serverName: _serverController.text.trim(),
      databaseName: _databaseController.text.trim(),
      useWindowsAuth: _useWindowsAuth,
      userName: _userController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'تم حفظ الإعدادات بنجاح'
              : provider.error ?? 'فشل حفظ الإعدادات'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
