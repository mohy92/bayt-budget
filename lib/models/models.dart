import 'package:material_ui/material_ui.dart';

enum TransactionType { expense, income }

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });

  static const List<CurrencyOption> all = [
    CurrencyOption(code: 'EGP', symbol: 'ج.م', name: 'جنيه مصري'),
    CurrencyOption(code: 'SAR', symbol: 'ر.س', name: 'ريال سعودي'),
    CurrencyOption(code: 'AED', symbol: 'د.إ', name: 'درهم إماراتي'),
    CurrencyOption(code: 'KWD', symbol: 'د.ك', name: 'دينار كويتي'),
    CurrencyOption(code: 'JOD', symbol: 'د.أ', name: 'دينار أردني'),
    CurrencyOption(code: 'QAR', symbol: 'ر.ق', name: 'ريال قطري'),
    CurrencyOption(code: 'USD', symbol: '\$', name: 'دولار أمريكي'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'يورو'),
  ];

  static CurrencyOption byCode(String code) {
    return all.firstWhere(
      (c) => c.code == code,
      orElse: () => all.first,
    );
  }
}

class AppCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const AppCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });

  static const List<AppCategory> expenseCategories = [
    AppCategory(
      id: 'groceries',
      name: 'بقالة وطعام',
      icon: Icons.shopping_basket_rounded,
      color: Color(0xFF0F766E),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'utilities',
      name: 'فواتير ومرافق',
      icon: Icons.bolt_rounded,
      color: Color(0xFFD97706),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'housing',
      name: 'إيجار وسكن',
      icon: Icons.home_rounded,
      color: Color(0xFF2563EB),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'health',
      name: 'صحة وأدوية',
      icon: Icons.local_hospital_rounded,
      color: Color(0xFFDC2626),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'transport',
      name: 'مواصلات',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF7C3AED),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'education',
      name: 'تعليم ومدارس',
      icon: Icons.school_rounded,
      color: Color(0xFF0284C7),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'clothing',
      name: 'ملابس ومستلزمات',
      icon: Icons.checkroom_rounded,
      color: Color(0xFFDB2777),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'maintenance',
      name: 'صيانة منزل',
      icon: Icons.build_rounded,
      color: Color(0xFF475569),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'entertainment',
      name: 'ترفيه وخروج',
      icon: Icons.celebration_rounded,
      color: Color(0xFFEA580C),
      type: TransactionType.expense,
    ),
    AppCategory(
      id: 'other_expense',
      name: 'مصروفات أخرى',
      icon: Icons.category_rounded,
      color: Color(0xFF64748B),
      type: TransactionType.expense,
    ),
  ];

  static const List<AppCategory> incomeCategories = [
    AppCategory(
      id: 'salary',
      name: 'راتب شهري',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF059669),
      type: TransactionType.income,
    ),
    AppCategory(
      id: 'freelance',
      name: 'عمل إضافي',
      icon: Icons.work_rounded,
      color: Color(0xFF0D9488),
      type: TransactionType.income,
    ),
    AppCategory(
      id: 'bonus',
      name: 'مكافأة أو دعم',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF2563EB),
      type: TransactionType.income,
    ),
    AppCategory(
      id: 'other_income',
      name: 'دخل آخر',
      icon: Icons.add_circle_rounded,
      color: Color(0xFF64748B),
      type: TransactionType.income,
    ),
  ];

  static AppCategory byId(String id, TransactionType type) {
    final list = type == TransactionType.expense
        ? expenseCategories
        : incomeCategories;
    return list.firstWhere(
      (c) => c.id == id,
      orElse: () => list.last,
    );
  }
}

class TransactionItem {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final String note;

  const TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'expense';
    return TransactionItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      type: typeName == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      categoryId: json['categoryId'] as String? ?? 'other_expense',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }

  TransactionItem copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}

class ShoppingItem {
  final String id;
  final String title;
  final double estimatedPrice;
  final String categoryId;
  final bool isChecked;
  final bool isConverted;

  const ShoppingItem({
    required this.id,
    required this.title,
    this.estimatedPrice = 0,
    this.categoryId = 'groceries',
    this.isChecked = false,
    this.isConverted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'estimatedPrice': estimatedPrice,
        'categoryId': categoryId,
        'isChecked': isChecked,
        'isConverted': isConverted,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble() ?? 0,
      categoryId: json['categoryId'] as String? ?? 'groceries',
      isChecked: json['isChecked'] as bool? ?? false,
      isConverted: json['isConverted'] as bool? ?? false,
    );
  }

  ShoppingItem copyWith({
    String? id,
    String? title,
    double? estimatedPrice,
    String? categoryId,
    bool? isChecked,
    bool? isConverted,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      title: title ?? this.title,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      categoryId: categoryId ?? this.categoryId,
      isChecked: isChecked ?? this.isChecked,
      isConverted: isConverted ?? this.isConverted,
    );
  }
}

class RecurringBill {
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final int dueDay;
  /// Format: 'yyyy-MM' strings for months where this bill has been paid.
  final List<String> paidMonths;

  const RecurringBill({
    required this.id,
    required this.title,
    required this.amount,
    this.categoryId = 'utilities',
    this.dueDay = 1,
    this.paidMonths = const [],
  });

  bool isPaidForMonth(DateTime month) {
    final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    return paidMonths.contains(key);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'categoryId': categoryId,
        'dueDay': dueDay,
        'paidMonths': paidMonths,
      };

  factory RecurringBill.fromJson(Map<String, dynamic> json) {
    return RecurringBill(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      categoryId: json['categoryId'] as String? ?? 'utilities',
      dueDay: (json['dueDay'] as num?)?.toInt() ?? 1,
      paidMonths: (json['paidMonths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  RecurringBill copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    int? dueDay,
    List<String>? paidMonths,
  }) {
    return RecurringBill(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      dueDay: dueDay ?? this.dueDay,
      paidMonths: paidMonths ?? this.paidMonths,
    );
  }
}

class SampleData {
  static List<TransactionItem> transactions(DateTime now) {
    DateTime d(int daysAgo) {
      final candidate = now.subtract(Duration(days: daysAgo));
      if (candidate.month == now.month && candidate.year == now.year) {
        return candidate;
      }
      return DateTime(now.year, now.month, 1);
    }

    return [
      TransactionItem(
        id: 't_inc_1',
        title: 'الراتب الشهري',
        amount: 15000,
        type: TransactionType.income,
        categoryId: 'salary',
        date: DateTime(now.year, now.month, 1),
        note: 'راتب الشهر الأساسي',
      ),
      TransactionItem(
        id: 't_inc_2',
        title: 'عمل إضافي',
        amount: 3500,
        type: TransactionType.income,
        categoryId: 'freelance',
        date: d(6),
        note: 'مشروع جانبي',
      ),
      TransactionItem(
        id: 't_exp_1',
        title: 'إيجار الشقة',
        amount: 4500,
        type: TransactionType.expense,
        categoryId: 'housing',
        date: DateTime(now.year, now.month, 2),
        note: 'إيجار الشهر الحالي',
      ),
      TransactionItem(
        id: 't_exp_2',
        title: 'سوبر ماركت الأسبوع',
        amount: 1850,
        type: TransactionType.expense,
        categoryId: 'groceries',
        date: d(1),
        note: 'خضار، فواكه، ألبان ومنظفات',
      ),
      TransactionItem(
        id: 't_exp_3',
        title: 'فاتورة الكهرباء',
        amount: 620,
        type: TransactionType.expense,
        categoryId: 'utilities',
        date: d(3),
        note: 'سداد فوري',
      ),
      TransactionItem(
        id: 't_exp_4',
        title: 'باقة الإنترنت المنزلي',
        amount: 320,
        type: TransactionType.expense,
        categoryId: 'utilities',
        date: d(4),
      ),
      TransactionItem(
        id: 't_exp_5',
        title: 'صيدلية وأدوية',
        amount: 480,
        type: TransactionType.expense,
        categoryId: 'health',
        date: d(2),
      ),
      TransactionItem(
        id: 't_exp_6',
        title: 'بنزين ومواصلات',
        amount: 750,
        type: TransactionType.expense,
        categoryId: 'transport',
        date: d(5),
      ),
      TransactionItem(
        id: 't_exp_7',
        title: 'خضار ولحوم',
        amount: 1200,
        type: TransactionType.expense,
        categoryId: 'groceries',
        date: d(7),
      ),
      TransactionItem(
        id: 't_exp_8',
        title: 'خروج عائلي',
        amount: 650,
        type: TransactionType.expense,
        categoryId: 'entertainment',
        date: d(0),
        note: 'عشاء نهاية الأسبوع',
      ),
    ];
  }

  static List<ShoppingItem> shoppingItems() => const [
        ShoppingItem(
          id: 's_1',
          title: 'أرز وزيت وسكر',
          estimatedPrice: 450,
          categoryId: 'groceries',
        ),
        ShoppingItem(
          id: 's_2',
          title: 'حليب وبيض وجبن',
          estimatedPrice: 280,
          categoryId: 'groceries',
        ),
        ShoppingItem(
          id: 's_3',
          title: 'منظفات للمطبخ',
          estimatedPrice: 190,
          categoryId: 'groceries',
          isChecked: true,
        ),
        ShoppingItem(
          id: 's_4',
          title: 'أدوات مكتبية للأولاد',
          estimatedPrice: 150,
          categoryId: 'education',
        ),
      ];

  static List<RecurringBill> recurringBills(DateTime now) {
    final monthKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
    return [
      RecurringBill(
        id: 'b_1',
        title: 'إيجار الشقة',
        amount: 4500,
        categoryId: 'housing',
        dueDay: 1,
        paidMonths: [monthKey],
      ),
      RecurringBill(
        id: 'b_2',
        title: 'فاتورة الكهرباء',
        amount: 600,
        categoryId: 'utilities',
        dueDay: 10,
        paidMonths: [monthKey],
      ),
      RecurringBill(
        id: 'b_3',
        title: 'فاتورة المياه',
        amount: 150,
        categoryId: 'utilities',
        dueDay: 15,
      ),
      RecurringBill(
        id: 'b_4',
        title: 'فاتورة الغاز',
        amount: 120,
        categoryId: 'utilities',
        dueDay: 18,
      ),
      RecurringBill(
        id: 'b_5',
        title: 'الإنترنت المنزلي',
        amount: 320,
        categoryId: 'utilities',
        dueDay: 20,
        paidMonths: [monthKey],
      ),
      RecurringBill(
        id: 'b_6',
        title: 'مصاريف المدارس / الدروس',
        amount: 1200,
        categoryId: 'education',
        dueDay: 25,
      ),
    ];
  }

  static Map<String, double> defaultCategoryBudgets() => {
        'groceries': 5000,
        'utilities': 1500,
        'housing': 4500,
        'health': 1000,
        'transport': 1500,
        'education': 1500,
        'clothing': 800,
        'maintenance': 500,
        'entertainment': 1000,
      };
}
