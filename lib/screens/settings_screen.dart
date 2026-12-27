import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  void _editMonthlyBudget(BuildContext context) {
    final ctrl = TextEditingController(
      text: state.monthlyBudget > 0
          ? state.monthlyBudget.toStringAsFixed(0)
          : '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الميزانية الشهرية للبيت'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'الحد الإجمالي (${state.currency.symbol})',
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
              state.setMonthlyBudget(val);
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _pickCurrency(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              'اختر العملة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ...CurrencyOption.all.map((opt) {
            final selected = opt.code == state.currencyCode;
            return ListTile(
              title: Text(opt.name),
              subtitle: Text('${opt.symbol} (${opt.code})'),
              trailing: selected
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: Theme.of(ctx).colorScheme.primary,
                    )
                  : null,
              onTap: () {
                state.setCurrency(opt.code);
                Navigator.pop(ctx);
              },
            );
          }),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح جميع البيانات؟'),
        content: const Text(
          'سيتم حذف كل المعاملات وقائمة المشتريات والفواتير المحفوظة على الهاتف ولا يمكن التراجع.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () {
              state.clearAllData();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم مسح جميع البيانات')),
              );
            },
            child: const Text('مسح الكل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.savings_outlined),
                  title: const Text('الميزانية الشهرية الإجمالية'),
                  subtitle: Text(
                    state.monthlyBudget > 0
                        ? '${formatAmount(state.monthlyBudget)} ${state.currency.symbol}'
                        : 'غير محددة',
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _editMonthlyBudget(context),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.currency_exchange_rounded),
                  title: const Text('العملة'),
                  subtitle: Text(
                    '${state.currency.name} (${state.currency.symbol})',
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _pickCurrency(context),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('الوضع الليلي'),
                  value: state.isDarkMode,
                  onChanged: state.toggleDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.copy_all_rounded),
                  title: const Text('تصدير البيانات (نسخ CSV)'),
                  subtitle: const Text(
                    'نسخ سجل المعاملات لمشاركته أو فتحه في Excel',
                  ),
                  onTap: () async {
                    final csv = state.exportCsv();
                    await Clipboard.setData(ClipboardData(text: csv));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ ملف البيانات (CSV) إلى الحافظة'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('تحميل بيانات تجريبية'),
                  subtitle: const Text('استبدال البيانات الحالية بأمثلة جاهزة'),
                  onTap: () {
                    state.restoreSampleData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تحميل البيانات التجريبية')),
                    );
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'مسح جميع البيانات',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () => _confirmClear(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'ميزانية البيت • الإصدار 1.0.0\nيعمل بالكامل بدون إنترنت ويحفظ بياناتك على هاتفك فقط',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
