import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'bayt_budget_data_v1';

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime get selectedMonth => _selectedMonth;

  String _currencyCode = 'EGP';
  String get currencyCode => _currencyCode;
  CurrencyOption get currency => CurrencyOption.byCode(_currencyCode);

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  double _monthlyBudget = 16000;
  double get monthlyBudget => _monthlyBudget;

  Map<String, double> _categoryBudgets = {};
  Map<String, double> get categoryBudgets => Map.unmodifiable(_categoryBudgets);

  List<TransactionItem> _transactions = [];
  List<TransactionItem> get transactions => List.unmodifiable(_transactions);

  List<ShoppingItem> _shoppingItems = [];
  List<ShoppingItem> get shoppingItems => List.unmodifiable(_shoppingItems);

  List<RecurringBill> _recurringBills = [];
  List<RecurringBill> get recurringBills => List.unmodifiable(_recurringBills);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _currencyCode = data['currencyCode'] as String? ?? 'EGP';
        _isDarkMode = data['isDarkMode'] as bool? ?? false;
        _monthlyBudget = (data['monthlyBudget'] as num?)?.toDouble() ?? 16000;

        final catMap = data['categoryBudgets'] as Map<String, dynamic>?;
        _categoryBudgets = catMap != null
            ? catMap.map((k, v) => MapEntry(k, (v as num).toDouble()))
            : {};

        final txList = data['transactions'] as List<dynamic>?;
        _transactions = txList != null
            ? txList
                .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
                .toList()
            : [];

        final shopList = data['shoppingItems'] as List<dynamic>?;
        _shoppingItems = shopList != null
            ? shopList
                .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
                .toList()
            : [];

        final billList = data['recurringBills'] as List<dynamic>?;
        _recurringBills = billList != null
            ? billList
                .map((e) => RecurringBill.fromJson(e as Map<String, dynamic>))
                .toList()
            : [];
      } else {
        _initSampleData();
        await _save();
      }
    } catch (_) {
      _initSampleData();
    }
    _isLoaded = true;
    notifyListeners();
  }

  void _initSampleData() {
    final now = DateTime.now();
    _currencyCode = 'EGP';
    _isDarkMode = false;
    _monthlyBudget = 16000;
    _categoryBudgets = SampleData.defaultCategoryBudgets();
    _transactions = SampleData.transactions(now);
    _shoppingItems = SampleData.shoppingItems();
    _recurringBills = SampleData.recurringBills(now);
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'currencyCode': _currencyCode,
        'isDarkMode': _isDarkMode,
        'monthlyBudget': _monthlyBudget,
        'categoryBudgets': _categoryBudgets,
        'transactions': _transactions.map((t) => t.toJson()).toList(),
        'shoppingItems': _shoppingItems.map((s) => s.toJson()).toList(),
        'recurringBills': _recurringBills.map((b) => b.toJson()).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Fail silently if storage is temporarily unavailable.
    }
  }

  void selectPreviousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    notifyListeners();
  }

  void selectNextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    notifyListeners();
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void setCurrency(String code) {
    _currencyCode = code;
    notifyListeners();
    _save();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
    _save();
  }

  void setMonthlyBudget(double budget) {
    _monthlyBudget = budget < 0 ? 0 : budget;
    notifyListeners();
    _save();
  }

  void setCategoryBudget(String categoryId, double limit) {
    if (limit <= 0) {
      _categoryBudgets.remove(categoryId);
    } else {
      _categoryBudgets[categoryId] = limit;
    }
    notifyListeners();
    _save();
  }

  // Monthly filtered transactions
  List<TransactionItem> get monthTransactions {
    return _transactions
        .where((t) =>
            t.date.year == _selectedMonth.year &&
            t.date.month == _selectedMonth.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get monthIncome {
    return monthTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get monthExpenses {
    return monthTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get monthBalance => monthIncome - monthExpenses;

  double get budgetRemaining => _monthlyBudget - monthExpenses;

  double get budgetUsedRatio {
    if (_monthlyBudget <= 0) return 0;
    return monthExpenses / _monthlyBudget;
  }

  double get dailyAverageExpense {
    final now = DateTime.now();
    int daysPassed;
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month) {
      daysPassed = now.day;
    } else {
      daysPassed =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    }
    if (daysPassed <= 0) return 0;
    return monthExpenses / daysPassed;
  }

  double get remainingDailyAllowance {
    final now = DateTime.now();
    final totalDaysInMonth =
        DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    if (_selectedMonth.year == now.year && _selectedMonth.month == now.month) {
      final daysLeft = (totalDaysInMonth - now.day + 1).clamp(1, 31);
      return budgetRemaining > 0 ? budgetRemaining / daysLeft : 0;
    }
    return 0;
  }

  Map<String, double> get expenseByCategory {
    final Map<String, double> map = {};
    for (final t in monthTransactions) {
      if (t.type == TransactionType.expense) {
        map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
      }
    }
    return map;
  }

  // Transaction CRUD
  void addTransaction(TransactionItem item) {
    _transactions.add(item);
    notifyListeners();
    _save();
  }

  void updateTransaction(TransactionItem item) {
    final idx = _transactions.indexWhere((t) => t.id == item.id);
    if (idx != -1) {
      _transactions[idx] = item;
      notifyListeners();
      _save();
    }
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    _save();
  }

  // Shopping List CRUD
  void addShoppingItem(ShoppingItem item) {
    _shoppingItems.insert(0, item);
    notifyListeners();
    _save();
  }

  void toggleShoppingItem(String id) {
    final idx = _shoppingItems.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _shoppingItems[idx] =
          _shoppingItems[idx].copyWith(isChecked: !_shoppingItems[idx].isChecked);
      notifyListeners();
      _save();
    }
  }

  void deleteShoppingItem(String id) {
    _shoppingItems.removeWhere((s) => s.id == id);
    notifyListeners();
    _save();
  }

  void convertShoppingItemToExpense(ShoppingItem item, double actualAmount) {
    addTransaction(
      TransactionItem(
        id: 't_${DateTime.now().microsecondsSinceEpoch}',
        title: item.title,
        amount: actualAmount,
        type: TransactionType.expense,
        categoryId: item.categoryId,
        date: DateTime.now(),
        note: 'من قائمة المشتريات',
      ),
    );
    final idx = _shoppingItems.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      _shoppingItems[idx] =
          _shoppingItems[idx].copyWith(isChecked: true, isConverted: true);
    }
    notifyListeners();
    _save();
  }

  void clearConvertedShoppingItems() {
    _shoppingItems.removeWhere((s) => s.isConverted);
    notifyListeners();
    _save();
  }

  // Recurring Bills CRUD
  void addRecurringBill(RecurringBill bill) {
    _recurringBills.add(bill);
    notifyListeners();
    _save();
  }

  void deleteRecurringBill(String id) {
    _recurringBills.removeWhere((b) => b.id == id);
    notifyListeners();
    _save();
  }

  void toggleBillPaidForSelectedMonth(RecurringBill bill,
      {bool logAsExpense = false}) {
    final key = monthKey(_selectedMonth);
    final idx = _recurringBills.indexWhere((b) => b.id == bill.id);
    if (idx == -1) return;

    final current = _recurringBills[idx];
    final updatedPaid = List<String>.from(current.paidMonths);
    if (updatedPaid.contains(key)) {
      updatedPaid.remove(key);
    } else {
      updatedPaid.add(key);
      if (logAsExpense) {
        final now = DateTime.now();
        final txDate = (now.year == _selectedMonth.year &&
                now.month == _selectedMonth.month)
            ? now
            : DateTime(_selectedMonth.year, _selectedMonth.month,
                bill.dueDay.clamp(1, 28));
        addTransaction(
          TransactionItem(
            id: 't_${DateTime.now().microsecondsSinceEpoch}',
            title: bill.title,
            amount: bill.amount,
            type: TransactionType.expense,
            categoryId: bill.categoryId,
            date: txDate,
            note: 'فاتورة ثابتة',
          ),
        );
      }
    }
    _recurringBills[idx] = current.copyWith(paidMonths: updatedPaid);
    notifyListeners();
    _save();
  }

  int get unpaidBillsCount {
    return _recurringBills
        .where((b) => !b.isPaidForMonth(_selectedMonth))
        .length;
  }

  String exportCsv() {
    final buf = StringBuffer();
    buf.writeln('التاريخ,النوع,الفئة,العنوان,المبلغ,العملة,ملاحظات');
    final sorted = List<TransactionItem>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    for (final t in sorted) {
      final cat = AppCategory.byId(t.categoryId, t.type);
      final typeLabel = t.type == TransactionType.expense ? 'مصروف' : 'دخل';
      final dateStr =
          '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}-${t.date.day.toString().padLeft(2, '0')}';
      final safeTitle = t.title.replaceAll(',', ' ');
      final safeNote = t.note.replaceAll(',', ' ');
      buf.writeln(
          '$dateStr,$typeLabel,${cat.name},$safeTitle,${t.amount},${currency.symbol},$safeNote');
    }
    return buf.toString();
  }

  void restoreSampleData() {
    _initSampleData();
    notifyListeners();
    _save();
  }

  void clearAllData() {
    _transactions = [];
    _shoppingItems = [];
    _recurringBills = [];
    _monthlyBudget = 0;
    _categoryBudgets = {};
    notifyListeners();
    _save();
  }
}
