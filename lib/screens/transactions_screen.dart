import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  final AppState state;

  const TransactionsScreen({super.key, required this.state});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _search = '';
  TransactionType? _filterType;
  String? _filterCategoryId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curr = widget.state.currency.symbol;

    final filtered = widget.state.monthTransactions.where((t) {
      if (_filterType != null && t.type != _filterType) return false;
      if (_filterCategoryId != null && t.categoryId != _filterCategoryId) {
        return false;
      }
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        final cat = AppCategory.byId(t.categoryId, t.type);
        final match = t.title.toLowerCase().contains(q) ||
            t.note.toLowerCase().contains(q) ||
            cat.name.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    // Group by calendar day
    final Map<String, List<TransactionItem>> grouped = {};
    final Map<String, DateTime> groupDates = {};
    for (final t in filtered) {
      final key = '${t.date.year}-${t.date.month}-${t.date.day}';
      grouped.putIfAbsent(key, () => []).add(t);
      groupDates[key] = t.date;
    }
    final keys = grouped.keys.toList()
      ..sort((a, b) => groupDates[b]!.compareTo(groupDates[a]!));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'سجل المعاملات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: widget.state.selectPreviousMonth,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          Center(
            child: Text(
              formatMonthYear(widget.state.selectedMonth),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.state.selectNextMonth,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'ابحث في المصاريف أو الملاحظات...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('الكل'),
                  selected: _filterType == null && _filterCategoryId == null,
                  onSelected: (_) => setState(() {
                    _filterType = null;
                    _filterCategoryId = null;
                  }),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('المصاريف'),
                  selected: _filterType == TransactionType.expense,
                  onSelected: (_) => setState(() {
                    _filterType = _filterType == TransactionType.expense
                        ? null
                        : TransactionType.expense;
                    _filterCategoryId = null;
                  }),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('الدخل'),
                  selected: _filterType == TransactionType.income,
                  onSelected: (_) => setState(() {
                    _filterType = _filterType == TransactionType.income
                        ? null
                        : TransactionType.income;
                    _filterCategoryId = null;
                  }),
                ),
                const SizedBox(width: 8),
                ...AppCategory.expenseCategories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      avatar: Icon(cat.icon, size: 16, color: cat.color),
                      label: Text(cat.name),
                      selected: _filterCategoryId == cat.id,
                      onSelected: (_) => setState(() {
                        _filterCategoryId =
                            _filterCategoryId == cat.id ? null : cat.id;
                        if (_filterCategoryId != null) {
                          _filterType = TransactionType.expense;
                        }
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 54,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 10),
                        const Text('لا توجد معاملات مطابقة'),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: keys.length,
                    itemBuilder: (context, index) {
                      final key = keys[index];
                      final items = grouped[key]!;
                      final date = groupDates[key]!;
                      final dayExpense = items
                          .where((t) => t.type == TransactionType.expense)
                          .fold(0.0, (s, t) => s + t.amount);
                      final dayIncome = items
                          .where((t) => t.type == TransactionType.income)
                          .fold(0.0, (s, t) => s + t.amount);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formatDateRelative(date),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Row(
                                  children: [
                                    if (dayIncome > 0)
                                      Text(
                                        '+${formatAmount(dayIncome)}',
                                        style: const TextStyle(
                                          color: Color(0xFF059669),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    if (dayIncome > 0 && dayExpense > 0)
                                      const Text('  •  ',
                                          style: TextStyle(fontSize: 12)),
                                    if (dayExpense > 0)
                                      Text(
                                        '-${formatAmount(dayExpense)} $curr',
                                        style: const TextStyle(
                                          color: Color(0xFFDC2626),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Card(
                            elevation: 0,
                            color: theme.colorScheme.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                for (int i = 0; i < items.length; i++) ...[
                                  _SwipeableTransactionRow(
                                    item: items[i],
                                    curr: curr,
                                    onTap: () => showTransactionSheet(
                                      context,
                                      widget.state,
                                      existing: items[i],
                                    ),
                                    onDelete: () => widget.state
                                        .deleteTransaction(items[i].id),
                                  ),
                                  if (i < items.length - 1)
                                    const Divider(
                                        height: 1, indent: 68, endIndent: 16),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SwipeableTransactionRow extends StatelessWidget {
  final TransactionItem item;
  final String curr;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SwipeableTransactionRow({
    required this.item,
    required this.curr,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = AppCategory.byId(item.categoryId, item.type);
    final isExpense = item.type == TransactionType.expense;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cat.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(cat.icon, color: cat.color, size: 22),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          item.note.isNotEmpty ? '${cat.name} • ${item.note}' : cat.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '${isExpense ? '-' : '+'}${formatAmount(item.amount)} $curr',
          style: TextStyle(
            color: isExpense
                ? const Color(0xFFDC2626)
                : const Color(0xFF059669),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
