import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';

class PlannerScreen extends StatefulWidget {
  final AppState state;

  const PlannerScreen({super.key, required this.state});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  void _showAddShoppingDialog() {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    String selectedCat = 'groceries';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة غرض للمشتريات'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'اسم الغرض (مثال: حليب، منظفات)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                        'السعر المتوقع (${widget.state.currency.symbol}) - اختياري',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: InputDecoration(
                    labelText: 'الفئة',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: AppCategory.expenseCategories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedCat = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                widget.state.addShoppingItem(
                  ShoppingItem(
                    id: 's_${DateTime.now().microsecondsSinceEpoch}',
                    title: title,
                    estimatedPrice: price,
                    categoryId: selectedCat,
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showConvertToExpenseDialog(ShoppingItem item) {
    final priceCtrl = TextEditingController(
      text: item.estimatedPrice > 0
          ? item.estimatedPrice.toStringAsFixed(0)
          : '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تحويل «${item.title}» لمصروف'),
        content: TextField(
          controller: priceCtrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'المبلغ الفعلي (${widget.state.currency.symbol})',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(priceCtrl.text.trim()) ?? 0;
              if (amount <= 0) return;
              widget.state.convertShoppingItemToExpense(item, amount);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم تسجيل «${item.title}» كمصروف'),
                ),
              );
            },
            child: const Text('تسجيل كمصروف'),
          ),
        ],
      ),
    );
  }

  void _showAddBillDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: '1');
    String selectedCat = 'utilities';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة فاتورة شهرية ثابتة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'اسم الفاتورة (مثال: كهرباء، إنترنت)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText:
                        'القيمة الشهرية (${widget.state.currency.symbol})',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dayCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'يوم الاستحقاق من الشهر (1 - 28)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: InputDecoration(
                    labelText: 'الفئة',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: AppCategory.expenseCategories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedCat = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final day =
                    (int.tryParse(dayCtrl.text.trim()) ?? 1).clamp(1, 28);
                if (title.isEmpty || amount <= 0) return;
                widget.state.addRecurringBill(
                  RecurringBill(
                    id: 'b_${DateTime.now().microsecondsSinceEpoch}',
                    title: title,
                    amount: amount,
                    dueDay: day,
                    categoryId: selectedCat,
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('حفظ الفاتورة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curr = widget.state.currency.symbol;
    final shopping = widget.state.shoppingItems;
    final bills = List<RecurringBill>.from(widget.state.recurringBills)
      ..sort((a, b) => a.dueDay.compareTo(b.dueDay));

    final shoppingTotal = shopping
        .where((s) => !s.isConverted)
        .fold(0.0, (sum, s) => sum + s.estimatedPrice);
    final billsTotal = bills.fold(0.0, (sum, b) => sum + b.amount);
    final paidBillsTotal = bills
        .where((b) => b.isPaidForMonth(widget.state.selectedMonth))
        .fold(0.0, (sum, b) => sum + b.amount);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'المشتريات والفواتير',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.shopping_cart_outlined),
                text: 'قائمة المشتريات',
              ),
              Tab(
                icon: Icon(Icons.receipt_long_outlined),
                text: 'الفواتير الثابتة',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Shopping list
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'التكلفة المتوقعة للمشتريات',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatAmount(shoppingTotal)} $curr',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        onPressed: _showAddShoppingDialog,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('إضافة غرض'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (shopping.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('قائمة المشتريات فارغة، أضف احتياجات البيت'),
                    ),
                  )
                else
                  Card(
                    elevation: 0,
                    color: theme.colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < shopping.length; i++) ...[
                          Builder(builder: (context) {
                            final item = shopping[i];
                            return ListTile(
                              leading: Checkbox(
                                value: item.isChecked,
                                onChanged: (_) =>
                                    widget.state.toggleShoppingItem(item.id),
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                item.isConverted
                                    ? 'تم تحويله إلى مصروف ✓'
                                    : (item.estimatedPrice > 0
                                        ? 'متوقع: ${formatAmount(item.estimatedPrice)} $curr'
                                        : 'بدون سعر متوقع'),
                                style: TextStyle(
                                  color: item.isConverted
                                      ? const Color(0xFF059669)
                                      : null,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!item.isConverted)
                                    IconButton(
                                      tooltip: 'تحويل إلى مصروف',
                                      onPressed: () =>
                                          _showConvertToExpenseDialog(item),
                                      icon: const Icon(
                                        Icons.add_card_rounded,
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'حذف',
                                    onPressed: () => widget.state
                                        .deleteShoppingItem(item.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (i < shopping.length - 1)
                            const Divider(height: 1, indent: 56, endIndent: 16),
                        ],
                      ],
                    ),
                  ),
                if (shopping.any((s) => s.isConverted)) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: widget.state.clearConvertedShoppingItems,
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('مسح العناصر التي تم تحويلها لمصاريف'),
                  ),
                ],
              ],
            ),

            // Tab 2: Recurring Bills
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'فواتير ${formatMonthYear(widget.state.selectedMonth)}',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatAmount(paidBillsTotal)} / ${formatAmount(billsTotal)} $curr',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        onPressed: _showAddBillDialog,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('فاتورة جديدة'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (bills.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('لا توجد فواتير شهرية مسجلة بعد'),
                    ),
                  )
                else
                  ...bills.map((bill) {
                    final paid = bill.isPaidForMonth(widget.state.selectedMonth);
                    final cat =
                        AppCategory.byId(bill.categoryId, TransactionType.expense);
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: (paid ? const Color(0xFF059669) : cat.color)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            paid ? Icons.check_circle_rounded : cat.icon,
                            color: paid ? const Color(0xFF059669) : cat.color,
                          ),
                        ),
                        title: Text(
                          bill.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'يوم ${bill.dueDay} من الشهر • ${formatAmount(bill.amount)} $curr',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!paid)
                              FilledButton.tonal(
                                onPressed: () {
                                  widget.state.toggleBillPaidForSelectedMonth(
                                    bill,
                                    logAsExpense: true,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'تم دفع «${bill.title}» وتسجيلها في المصاريف',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('سداد'),
                              )
                            else
                              TextButton(
                                onPressed: () =>
                                    widget.state.toggleBillPaidForSelectedMonth(
                                  bill,
                                ),
                                child: const Text('مدفوعة ✓'),
                              ),
                            IconButton(
                              onPressed: () =>
                                  widget.state.deleteRecurringBill(bill.id),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
