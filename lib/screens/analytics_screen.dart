import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import '../widgets/donut_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  final AppState state;

  const AnalyticsScreen({super.key, required this.state});

  void _editCategoryBudget(BuildContext context, AppCategory cat) {
    final current = state.categoryBudgets[cat.id] ?? 0;
    final ctrl = TextEditingController(
      text: current > 0 ? current.toStringAsFixed(0) : '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('حد الميزانية: ${cat.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'الحد الشهري (${state.currency.symbol})',
            hintText: 'اتركه فارغاً لإزالة الحد',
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
              final val = double.tryParse(ctrl.text.trim()) ?? 0;
              state.setCategoryBudget(cat.id, val);
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curr = state.currency.symbol;
    final expMap = state.expenseByCategory;
    final totalExp = state.monthExpenses;

    final sortedEntries = expMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final segments = sortedEntries.map((e) {
      final cat = AppCategory.byId(e.key, TransactionType.expense);
      return DonutSegment(
        label: cat.name,
        value: e.value,
        color: cat.color,
      );
    }).toList();

    final topCategoryName = sortedEntries.isNotEmpty
        ? AppCategory.byId(sortedEntries.first.key, TransactionType.expense)
            .name
        : '—';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإحصائيات والميزانية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: state.selectPreviousMonth,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          Center(
            child: Text(
              formatMonthYear(state.selectedMonth),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: state.selectNextMonth,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Insight cards row
          Row(
            children: [
              Expanded(
                child: _InsightCard(
                  icon: Icons.today_rounded,
                  label: 'متوسط الصرف اليومي',
                  value: '${formatAmount(state.dailyAverageExpense)} $curr',
                  color: const Color(0xFF0F766E),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightCard(
                  icon: Icons.savings_rounded,
                  label: 'المتاح يومياً',
                  value: state.monthlyBudget > 0
                      ? '${formatAmount(state.remainingDailyAllowance)} $curr'
                      : 'حدد ميزانية',
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _InsightCard(
            icon: Icons.trending_up_rounded,
            label: 'أعلى فئة إنفاق هذا الشهر',
            value: sortedEntries.isNotEmpty
                ? '$topCategoryName (${formatAmount(sortedEntries.first.value)} $curr)'
                : 'لا توجد مصاريف بعد',
            color: const Color(0xFFD97706),
          ),
          const SizedBox(height: 18),

          // Donut chart card
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'توزيع المصاريف حسب الفئة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DonutChart(
                    segments: segments,
                    total: totalExp,
                    centerTitle: 'إجمالي المصاريف',
                    centerValue: '${formatAmount(totalExp)} $curr',
                  ),
                  if (sortedEntries.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: sortedEntries.map((e) {
                        final cat =
                            AppCategory.byId(e.key, TransactionType.expense);
                        final pct = totalExp > 0
                            ? (e.value / totalExp * 100).toStringAsFixed(1)
                            : '0';
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: cat.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${cat.name} ($pct%)',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Category budget limits
          Text(
            'حدود الميزانية لكل فئة (اضغط للتعديل)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (int i = 0;
                    i < AppCategory.expenseCategories.length;
                    i++) ...[
                  Builder(builder: (context) {
                    final cat = AppCategory.expenseCategories[i];
                    final spent = expMap[cat.id] ?? 0;
                    final limit = state.categoryBudgets[cat.id] ?? 0;
                    final ratio = limit > 0 ? (spent / limit) : 0.0;
                    final isOver = limit > 0 && spent > limit;

                    return InkWell(
                      onTap: () => _editCategoryBudget(context, cat),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: cat.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(cat.icon,
                                      color: cat.color, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cat.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        limit > 0
                                            ? 'من أصل ${formatAmount(limit)} $curr'
                                            : 'اضغط لتحديد حد شهري',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${formatAmount(spent)} $curr',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isOver
                                        ? const Color(0xFFDC2626)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                            if (limit > 0) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio.clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor:
                                      theme.colorScheme.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isOver
                                        ? const Color(0xFFDC2626)
                                        : cat.color,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                  if (i < AppCategory.expenseCategories.length - 1)
                    const Divider(height: 1, indent: 64, endIndent: 14),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InsightCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
