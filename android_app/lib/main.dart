import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HumaPayApp());
}

class HumaPayColors {
  static const navy900 = Color(0xFF0B1528);
  static const navy800 = Color(0xFF13223D);
  static const sky500 = Color(0xFF29B6F6);
  static const sky600 = Color(0xFF0284C7);
  static const sky50 = Color(0xFFF0F9FF);
  static const bgPage = Color(0xFFF4F7FB);
  static const textPrimary = Color(0xFF0B1528);
  static const textSecondary = Color(0xFF475569);
  static const textMuted = Color(0xFF64748B);
  static const borderLight = Color(0xFFE2E8F0);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final List<int> chips;

  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.chips,
  });
}

const Map<String, CurrencyInfo> kCurrencies = {
  'DZD': CurrencyInfo(
    code: 'DZD',
    symbol: 'د.ج',
    name: 'الدينار الجزائري',
    chips: [100, 500, 1000, 2000],
  ),
  'EUR': CurrencyInfo(
    code: 'EUR',
    symbol: '€',
    name: 'اليورو',
    chips: [5, 10, 20, 50],
  ),
  'USD': CurrencyInfo(
    code: 'USD',
    symbol: '\$',
    name: 'الدولار الأمريكي',
    chips: [5, 10, 20, 50],
  ),
  'SAR': CurrencyInfo(
    code: 'SAR',
    symbol: 'ر.س',
    name: 'الريال السعودي',
    chips: [10, 50, 100, 200],
  ),
  'MAD': CurrencyInfo(
    code: 'MAD',
    symbol: 'د.م',
    name: 'الدرهم المغربي',
    chips: [20, 50, 100, 200],
  ),
  'TND': CurrencyInfo(
    code: 'TND',
    symbol: 'د.ت',
    name: 'الدينار التونسي',
    chips: [10, 20, 50, 100],
  ),
};

class ExpenseCategory {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Color bgColor;

  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.bgColor,
  });
}

const List<ExpenseCategory> kCategories = [
  ExpenseCategory(
    id: 'food',
    name: 'طعام',
    emoji: '🍽️',
    color: Color(0xFF29B6F6),
    bgColor: Color(0xFFE0F2FE),
  ),
  ExpenseCategory(
    id: 'transport',
    name: 'نقل',
    emoji: '🚗',
    color: Color(0xFF0B1528),
    bgColor: Color(0xFFE2E8F0),
  ),
  ExpenseCategory(
    id: 'bills',
    name: 'فواتير',
    emoji: '⚡',
    color: Color(0xFFF59E0B),
    bgColor: Color(0xFFFEF3C7),
  ),
  ExpenseCategory(
    id: 'shopping',
    name: 'تسوق',
    emoji: '🛍️',
    color: Color(0xFF10B981),
    bgColor: Color(0xFFD1FAE5),
  ),
  ExpenseCategory(
    id: 'health',
    name: 'صحة',
    emoji: '💊',
    color: Color(0xFFEF4444),
    bgColor: Color(0xFFFEE2E2),
  ),
  ExpenseCategory(
    id: 'entertainment',
    name: 'ترفيه',
    emoji: '🎮',
    color: Color(0xFF0284C7),
    bgColor: Color(0xFFDBEAFE),
  ),
  ExpenseCategory(
    id: 'education',
    name: 'تعليم',
    emoji: '📚',
    color: Color(0xFF14B8A6),
    bgColor: Color(0xFFCCFBF1),
  ),
  ExpenseCategory(
    id: 'other',
    name: 'أخرى',
    emoji: '📦',
    color: Color(0xFF64748B),
    bgColor: Color(0xFFF1F5F9),
  ),
];

ExpenseCategory findCategory(String id) {
  return kCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kCategories.last,
  );
}

class ExpenseItem {
  final String id;
  final double amount;
  final String categoryId;
  final String note;
  final String date; // YYYY-MM-DD
  final int createdAt;

  ExpenseItem({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.note,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'category': categoryId,
        'note': note,
        'date': date,
        'createdAt': createdAt,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: (json['id'] ?? '').toString(),
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        categoryId: (json['category'] ?? 'other').toString(),
        note: (json['note'] ?? '').toString(),
        date: (json['date'] ?? '').toString(),
        createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      );
}

class LocalStorageService {
  static const _channel = MethodChannel('com.humapay.humapay/storage');
  static const _storageKey = 'humapay_app_state_v1';

  static Future<String?> readStateRaw() async {
    try {
      return await _channel.invokeMethod<String>('getString', {'key': _storageKey});
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeStateRaw(String value) async {
    try {
      await _channel.invokeMethod<bool>('setString', {'key': _storageKey, 'value': value});
    } catch (_) {}
  }
}

class HumaPayApp extends StatelessWidget {
  const HumaPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HumaPay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: HumaPayColors.sky500,
          primary: HumaPayColors.navy900,
          secondary: HumaPayColors.sky500,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: HumaPayColors.bgPage,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HumaPayHomeShell(),
    );
  }
}

class HumaPayHomeShell extends StatefulWidget {
  const HumaPayHomeShell({super.key});

  @override
  State<HumaPayHomeShell> createState() => _HumaPayHomeShellState();
}

class _HumaPayHomeShellState extends State<HumaPayHomeShell> {
  int _tabIndex = 0;
  bool _loading = true;

  String _currencyCode = 'DZD';
  double _monthlyBudget = 40000;
  int _alertThreshold = 80;
  String? _dismissedAlertKey;
  List<ExpenseItem> _expenses = [];

  // Quick add state
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _searchController = TextEditingController();
  String _selectedCategory = 'food';
  String _filterCategory = 'all';
  DateTime _selectedDate = DateTime.now();

  // Settings controllers
  final _budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _searchController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  static String _formatDateStr(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _todayStr() => _formatDateStr(DateTime.now());

  static String _offsetDateStr(int daysAgo) =>
      _formatDateStr(DateTime.now().subtract(Duration(days: daysAgo)));

  List<ExpenseItem> _seedExpenses() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return [
      ExpenseItem(
        id: 'seed-1',
        amount: 850,
        categoryId: 'food',
        note: 'غداء ومشروبات',
        date: _todayStr(),
        createdAt: now - 3600000,
      ),
      ExpenseItem(
        id: 'seed-2',
        amount: 400,
        categoryId: 'transport',
        note: 'مواصلات يومية',
        date: _todayStr(),
        createdAt: now - 7200000,
      ),
      ExpenseItem(
        id: 'seed-3',
        amount: 3200,
        categoryId: 'bills',
        note: 'فاتورة الإنترنت',
        date: _offsetDateStr(1),
        createdAt: now - 86400000,
      ),
      ExpenseItem(
        id: 'seed-4',
        amount: 2500,
        categoryId: 'shopping',
        note: 'مستلزمات منزلية',
        date: _offsetDateStr(2),
        createdAt: now - 172800000,
      ),
      ExpenseItem(
        id: 'seed-5',
        amount: 1200,
        categoryId: 'food',
        note: 'مشتريات السوبرماركت',
        date: _offsetDateStr(4),
        createdAt: now - 345600000,
      ),
    ];
  }

  Future<void> _loadInitialState() async {
    final raw = await LocalStorageService.readStateRaw();
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final cur = (decoded['currency'] ?? 'DZD').toString();
        _currencyCode = kCurrencies.containsKey(cur) ? cur : 'DZD';
        _monthlyBudget = (decoded['monthlyBudget'] as num?)?.toDouble() ?? 40000;
        if (_monthlyBudget <= 0) _monthlyBudget = 40000;
        _alertThreshold = (decoded['alertThreshold'] as num?)?.toInt() ?? 80;
        _dismissedAlertKey = decoded['dismissedAlertKey'] as String?;
        final list = (decoded['expenses'] as List<dynamic>? ?? [])
            .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
            .toList();
        _expenses = list;
      } catch (_) {
        _expenses = _seedExpenses();
      }
    } else {
      _expenses = _seedExpenses();
      await _persistState();
    }
    _budgetController.text = _formatPlainNumber(_monthlyBudget);
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _persistState() async {
    final payload = jsonEncode({
      'currency': _currencyCode,
      'monthlyBudget': _monthlyBudget,
      'alertThreshold': _alertThreshold,
      'dismissedAlertKey': _dismissedAlertKey,
      'expenses': _expenses.map((e) => e.toJson()).toList(),
    });
    await LocalStorageService.writeStateRaw(payload);
  }

  CurrencyInfo get _currency => kCurrencies[_currencyCode] ?? kCurrencies['DZD']!;

  String _formatPlainNumber(double val) {
    final isWhole = (val - val.round()).abs() < 0.005;
    final str = isWhole ? val.round().toString() : val.toStringAsFixed(2);
    final parts = str.split('.');
    final intPart = parts[0];
    final neg = intPart.startsWith('-');
    final digits = neg ? intPart.substring(1) : intPart;
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromRight = digits.length - i;
      if (i > 0 && posFromRight % 3 == 0) {
        buf.write(',');
      }
      buf.write(digits[i]);
    }
    final formattedInt = '${neg ? '-' : ''}${buf.toString()}';
    return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt;
  }

  String _formatMoney(double val, {bool withSymbol = true}) {
    final numStr = _formatPlainNumber(val);
    return withSymbol ? '$numStr ${_currency.symbol}' : numStr;
  }

  double get _todayTotal {
    final today = _todayStr();
    return _expenses
        .where((e) => e.date == today)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  int get _todayCount {
    final today = _todayStr();
    return _expenses.where((e) => e.date == today).length;
  }

  String get _monthPrefix => _todayStr().substring(0, 7);

  double get _monthTotal {
    return _expenses
        .where((e) => e.date.startsWith(_monthPrefix))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> get _monthCategoryTotals {
    final map = <String, double>{};
    for (final e in _expenses) {
      if (e.date.startsWith(_monthPrefix)) {
        map[e.categoryId] = (map[e.categoryId] ?? 0) + e.amount;
      }
    }
    return map;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: HumaPayColors.navy900,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _addExpense() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showSnack('الرجاء إدخال مبلغ صحيح');
      return;
    }

    final item = ExpenseItem(
      id: 'exp-${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      categoryId: _selectedCategory,
      note: _noteController.text.trim(),
      date: _formatDateStr(_selectedDate),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    setState(() {
      _expenses.insert(0, item);
      _dismissedAlertKey = null;
      _amountController.clear();
      _noteController.clear();
      _selectedDate = DateTime.now();
    });

    await _persistState();
    _showSnack('تم تسجيل ${_formatMoney(amount)} بنجاح');
  }

  Future<void> _deleteExpense(String id) async {
    setState(() {
      _expenses.removeWhere((e) => e.id == id);
    });
    await _persistState();
    _showSnack('تم حذف المصروف');
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: HumaPayColors.borderLight),
        ),
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    children: [
                      TextSpan(
                        text: 'Huma',
                        style: TextStyle(color: HumaPayColors.navy900),
                      ),
                      TextSpan(
                        text: 'Pay',
                        style: TextStyle(color: HumaPayColors.sky500),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: HumaPayColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'محفوظ محلياً • Offline',
                      style: TextStyle(
                        fontSize: 11,
                        color: HumaPayColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: InkWell(
              onTap: () => setState(() => _tabIndex = 2),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: HumaPayColors.sky50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: Row(
                  children: [
                    Text(
                      _currency.code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: HumaPayColors.navy900,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: HumaPayColors.navy900,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildHomeTab(),
          _buildAnalyticsTab(),
          _buildSettingsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: Colors.white,
        indicatorColor: HumaPayColors.sky50,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: HumaPayColors.sky600),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart, color: HumaPayColors.sky600),
            label: 'التحليلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune, color: HumaPayColors.sky600),
            label: 'الميزانية',
          ),
        ],
      ),
    );
  }

  Widget? _buildSmartAlertBanner() {
    final monthSpent = _monthTotal;
    final remaining = _monthlyBudget - monthSpent;
    final percent = _monthlyBudget > 0 ? ((monthSpent / _monthlyBudget) * 100).round() : 0;

    String? alertKey;
    Color bg = HumaPayColors.sky50;
    Color border = const Color(0xFFBAE6FD);
    Color textColor = HumaPayColors.navy900;
    String emoji = '💡';
    String title = '';
    String message = '';

    if (percent >= 100) {
      alertKey = 'over-$_monthPrefix';
      bg = const Color(0xFFFEF2F2);
      border = const Color(0xFFFECACA);
      textColor = const Color(0xFF991B1B);
      emoji = '🚨';
      title = 'تجاوزت حد الميزانية الشهرية!';
      message = 'لقد تجاوزت ميزانيتك بمقدار ${_formatMoney(remaining.abs())}.';
    } else if (percent >= _alertThreshold) {
      alertKey = 'warn-$_alertThreshold-$_monthPrefix';
      bg = const Color(0xFFFFFBEB);
      border = const Color(0xFFFDE68A);
      textColor = const Color(0xFF92400E);
      emoji = '⚠️';
      title = 'تنبيه ذكي: استهلكت $percent% من الميزانية';
      message = 'تبقى لك ${_formatMoney(remaining)} حتى نهاية الشهر.';
    } else if (monthSpent > 0) {
      final entries = _monthCategoryTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (entries.isNotEmpty && entries.first.value / monthSpent >= 0.45) {
        final topCat = findCategory(entries.first.key);
        final share = ((entries.first.value / monthSpent) * 100).round();
        alertKey = 'top-${topCat.id}-$share';
        title = 'ملاحظة ذكية: أعلى إنفاق في "${topCat.name}"';
        message = 'تستحوذ فئة ${topCat.name} على $share% من مصاريفك هذا الشهر.';
      }
    }

    if (alertKey == null || _dismissedAlertKey == alertKey) return null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: TextStyle(fontSize: 12.5, color: textColor),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18, color: textColor),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () async {
              setState(() => _dismissedAlertKey = alertKey);
              await _persistState();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final monthSpent = _monthTotal;
    final remaining = _monthlyBudget - monthSpent;
    final percent = _monthlyBudget > 0 ? ((monthSpent / _monthlyBudget) * 100).round() : 0;
    final progressColor = percent >= 100
        ? HumaPayColors.danger
        : percent >= _alertThreshold
            ? HumaPayColors.warning
            : HumaPayColors.sky500;

    final query = _searchController.text.trim().toLowerCase();
    final filteredExpenses = _expenses.where((e) {
      if (_filterCategory != 'all' && e.categoryId != _filterCategory) return false;
      if (query.isNotEmpty) {
        final catName = findCategory(e.categoryId).name.toLowerCase();
        final note = e.note.toLowerCase();
        if (!catName.contains(query) &&
            !note.contains(query) &&
            !e.amount.toString().contains(query)) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final cmp = b.date.compareTo(a.date);
        return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
      });

    final alertBanner = _buildSmartAlertBanner();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (alertBanner != null) alertBanner,

        // Summary Hero Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [HumaPayColors.navy900, HumaPayColors.navy800],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: HumaPayColors.navy900.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'صُرف اليوم',
                          style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatMoney(_todayTotal),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _todayCount == 0
                              ? 'لا توجد مصاريف اليوم'
                              : '$_todayCount ${_todayCount == 1 ? 'عملية اليوم' : 'عمليات اليوم'}',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 56, color: Colors.white24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'المتبقي من الشهر',
                          style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatMoney(remaining),
                          style: TextStyle(
                            color: remaining < 0
                                ? const Color(0xFFFCA5A5)
                                : HumaPayColors.sky500,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'من ميزانية ${_formatMoney(_monthlyBudget)}',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'استهلاك الشهر (${_formatMoney(monthSpent)})',
                          style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12),
                        ),
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (percent / 100).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Quick Add Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'تسجيل مصروف سريع',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: HumaPayColors.navy900,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: HumaPayColors.sky50,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'في ثوانٍ',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: HumaPayColors.sky600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: HumaPayColors.navy900,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        suffixText: _currency.symbol,
                        suffixStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: HumaPayColors.textMuted,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: HumaPayColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: HumaPayColors.borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: HumaPayColors.sky500,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: _addExpense,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HumaPayColors.navy900,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text(
                      'إضافة',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Quick Amount Chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _currency.chips.map((val) {
                  return ActionChip(
                    label: Text(
                      '+${_formatPlainNumber(val.toDouble())}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                    backgroundColor: const Color(0xFFF8FAFC),
                    side: const BorderSide(color: HumaPayColors.borderLight),
                    shape: const StadiumBorder(),
                    onPressed: () {
                      final cur = double.tryParse(_amountController.text.trim()) ?? 0;
                      _amountController.text = _formatPlainNumber(cur + val).replaceAll(',', '');
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // Category Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kCategories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final cat = kCategories[index];
                  final selected = cat.id == _selectedCategory;
                  return InkWell(
                    onTap: () => setState(() => _selectedCategory = cat.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected ? HumaPayColors.sky50 : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? HumaPayColors.sky500
                              : HumaPayColors.borderLight,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 2),
                          Text(
                            cat.name,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                              color: selected
                                  ? HumaPayColors.navy900
                                  : HumaPayColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Note + Date
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        hintText: 'ملاحظة سريعة (اختياري)...',
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: HumaPayColors.borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: HumaPayColors.borderLight),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: HumaPayColors.borderLight),
                      ),
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text(
                        _formatDateStr(_selectedDate) == _todayStr()
                            ? 'اليوم'
                            : _formatDateStr(_selectedDate),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Recent Transactions Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'أحدث المصاريف',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: HumaPayColors.navy900,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _filterCategory,
                    underline: const SizedBox.shrink(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: HumaPayColors.navy900,
                    ),
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('كل الفئات')),
                      ...kCategories.map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.emoji} ${c.name}'),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _filterCategory = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث في مصاريفك...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: HumaPayColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: HumaPayColors.borderLight),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (filteredExpenses.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Text('🧾', style: TextStyle(fontSize: 34)),
                      SizedBox(height: 6),
                      Text(
                        'لا توجد مصاريف مطابقة',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                )
              else
                ...filteredExpenses.map((exp) {
                  final cat = findCategory(exp.categoryId);
                  final dateLabel = exp.date == _todayStr()
                      ? 'اليوم'
                      : exp.date == _offsetDateStr(1)
                          ? 'أمس'
                          : exp.date;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: cat.bgColor,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exp.note.isNotEmpty ? exp.note : cat.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: HumaPayColors.navy900,
                                ),
                              ),
                              Text(
                                '${cat.name} • $dateLabel',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: HumaPayColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatMoney(exp.amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: HumaPayColors.navy900,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: HumaPayColors.textMuted,
                          ),
                          onPressed: () => _deleteExpense(exp.id),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    final monthSpent = _monthTotal;
    final entries = _monthCategoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String topInsight = 'لا توجد مصاريف هذا الشهر بعد';
    if (entries.isNotEmpty && monthSpent > 0) {
      final topCat = findCategory(entries.first.key);
      final pct = ((entries.first.value / monthSpent) * 100).round();
      topInsight = 'الأكثر إنفاقاً: ${topCat.emoji} ${topCat.name} ($pct%)';
    }

    // Last 7 days data
    final dayNames = ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    final days = List.generate(7, (idx) {
      final daysAgo = 6 - idx;
      final dt = DateTime.now().subtract(Duration(days: daysAgo));
      final dateStr = _formatDateStr(dt);
      final total = _expenses
          .where((e) => e.date == dateStr)
          .fold(0.0, (s, e) => s + e.amount);
      final label = daysAgo == 0 ? 'اليوم' : dayNames[dt.weekday % 7];
      return _DaySpend(label: label, total: total, isToday: daysAgo == 0);
    });

    final dailyAvg = days.fold(0.0, (s, d) => s + d.total) / 7;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'أين تذهب أموالك؟',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: HumaPayColors.navy900,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: HumaPayColors.sky50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: Text(
                  topInsight,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: HumaPayColors.navy900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Donut Chart Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'توزيع المصاريف حسب الفئة',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _formatMoney(monthSpent),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: HumaPayColors.sky600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 175,
                height: 175,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    entries: entries,
                    total: monthSpent,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'إجمالي الشهر',
                          style: TextStyle(fontSize: 11, color: HumaPayColors.textMuted),
                        ),
                        Text(
                          _formatMoney(monthSpent, withSymbol: false),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: HumaPayColors.navy900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ...entries.map((entry) {
                final cat = findCategory(entry.key);
                final pct = monthSpent > 0 ? ((entry.value / monthSpent) * 100).round() : 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: cat.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${cat.emoji} ${cat.name}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          Text(
                            '${_formatMoney(entry.value)} ($pct%)',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (pct / 100).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: AlwaysStoppedAnimation<Color>(cat.color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 7-Day Bar Chart
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'الإنفاق اليومي (آخر 7 أيام)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'المتوسط: ${_formatMoney(dailyAvg)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: HumaPayColors.sky600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 160,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: days.map((d) {
                    final maxVal = days.map((e) => e.total).reduce(math.max);
                    final ratio = maxVal > 0 ? (d.total / maxVal) : 0.0;
                    final barHeight = d.total > 0 ? math.max(ratio * 105, 10.0) : 5.0;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (d.total > 0)
                            Text(
                              _formatMoney(d.total, withSymbol: false),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: HumaPayColors.textSecondary,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: d.isToday
                                  ? HumaPayColors.sky500
                                  : d.total > 0
                                      ? HumaPayColors.navy900
                                      : const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            d.label,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: HumaPayColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الميزانية والتنبيهات الذكية',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'حدد سقفك الشهري لتصلك تنبيهات ذكية قبل تجاوز الميزانية.',
                style: TextStyle(fontSize: 12.5, color: HumaPayColors.textMuted),
              ),
              const SizedBox(height: 16),
              Text(
                'الميزانية الشهرية (${_currency.symbol})',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _budgetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: HumaPayColors.borderLight),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'تنبيه ذكي عند الوصول إلى',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  Text(
                    '$_alertThreshold%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: HumaPayColors.sky600,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _alertThreshold.toDouble(),
                min: 50,
                max: 95,
                divisions: 9,
                activeColor: HumaPayColors.sky500,
                onChanged: (v) => setState(() => _alertThreshold = v.round()),
              ),
              const SizedBox(height: 8),
              const Text(
                'العملة الافتراضية',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _currencyCode,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: HumaPayColors.borderLight),
                  ),
                ),
                items: kCurrencies.values
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.code,
                        child: Text('${c.name} (${c.code} - ${c.symbol})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _currencyCode = v);
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final parsed = double.tryParse(
                      _budgetController.text.replaceAll(',', '').trim(),
                    );
                    if (parsed == null || parsed <= 0) {
                      _showSnack('الرجاء إدخال ميزانية صحيحة');
                      return;
                    }
                    setState(() {
                      _monthlyBudget = parsed;
                      _dismissedAlertKey = null;
                    });
                    await _persistState();
                    _showSnack('تم حفظ إعدادات الميزانية والعملة');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HumaPayColors.navy900,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'حفظ الإعدادات',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: HumaPayColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'البيانات والخصوصية (Offline)',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'جميع مصاريفك محفوظة بأمان على هاتفك وتعمل بدون إنترنت.',
                style: TextStyle(fontSize: 12.5, color: HumaPayColors.textMuted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('مسح جميع المصاريف؟'),
                        content: const Text(
                          'لا يمكن التراجع عن هذا الإجراء بعد تأكيده.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(
                              'مسح الكل',
                              style: TextStyle(color: HumaPayColors.danger),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      setState(() {
                        _expenses.clear();
                        _dismissedAlertKey = null;
                      });
                      await _persistState();
                      _showSnack('تم مسح جميع المصاريف');
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: HumaPayColors.danger,
                    side: const BorderSide(color: Color(0xFFFECACA)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('مسح جميع المصاريف'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DaySpend {
  final String label;
  final double total;
  final bool isToday;

  _DaySpend({required this.label, required this.total, required this.isToday});
}

class _DonutChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> entries;
  final double total;

  _DonutChartPainter({required this.entries, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    const strokeWidth = 22.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (entries.isEmpty || total <= 0) {
      canvas.drawCircle(center, radius, bgPaint);
      return;
    }

    double startAngle = -math.pi / 2;
    for (final entry in entries) {
      final cat = findCategory(entry.key);
      final sweep = (entry.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = cat.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.entries.length != entries.length;
}
