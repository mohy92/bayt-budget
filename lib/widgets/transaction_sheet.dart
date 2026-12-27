import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';

Future<void> showTransactionSheet(
  BuildContext context,
  AppState state, {
  TransactionType initialType = TransactionType.expense,
  TransactionItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _TransactionSheetBody(
      state: state,
      initialType: existing?.type ?? initialType,
      existing: existing,
    ),
  );
}

class _TransactionSheetBody extends StatefulWidget {
  final AppState state;
  final TransactionType initialType;
  final TransactionItem? existing;

  const _TransactionSheetBody({
    required this.state,
    required this.initialType,
    this.existing,
  });

  @override
  State<_TransactionSheetBody> createState() => _TransactionSheetBodyState();
}

class _TransactionSheetBodyState extends State<_TransactionSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late String _categoryId;
  late DateTime _date;
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    if (widget.existing != null) {
      _categoryId = widget.existing!.categoryId;
      _date = widget.existing!.date;
      _titleController = TextEditingController(text: widget.existing!.title);
      _amountController = TextEditingController(
        text: widget.existing!.amount == widget.existing!.amount.roundToDouble()
            ? widget.existing!.amount.toStringAsFixed(0)
            : widget.existing!.amount.toString(),
      );
      _noteController = TextEditingController(text: widget.existing!.note);
    } else {
      _categoryId = _type == TransactionType.expense
          ? AppCategory.expenseCategories.first.id
          : AppCategory.incomeCategories.first.id;
      final now = DateTime.now();
      final sel = widget.state.selectedMonth;
      _date = (now.year == sel.year && now.month == sel.month)
          ? now
          : DateTime(sel.year, sel.month, 1);
      _titleController = TextEditingController();
      _amountController = TextEditingController();
      _noteController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _switchType(TransactionType newType) {
    if (_type == newType) return;
    setState(() {
      _type = newType;
      _categoryId = newType == TransactionType.expense
          ? AppCategory.expenseCategories.first.id
          : AppCategory.incomeCategories.first.id;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '').trim()) ?? 0;
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    if (widget.existing != null) {
      widget.state.updateTransaction(
        widget.existing!.copyWith(
          title: title,
          amount: amount,
          type: _type,
          categoryId: _categoryId,
          date: _date,
          note: note,
        ),
      );
    } else {
      widget.state.addTransaction(
        TransactionItem(
          id: 't_${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          amount: amount,
          type: _type,
          categoryId: _categoryId,
          date: _date,
          note: note,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = _type == TransactionType.expense
        ? AppCategory.expenseCategories
        : AppCategory.incomeCategories;
    final isExpense = _type == TransactionType.expense;
    final accent = isExpense
        ? const Color(0xFFDC2626)
        : const Color(0xFF059669);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing != null
                        ? 'تعديل المعاملة'
                        : (isExpense ? 'إضافة مصروف جديد' : 'إضافة دخل جديد'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.existing != null)
                    IconButton(
                      onPressed: () {
                        widget.state.deleteTransaction(widget.existing!.id);
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: theme.colorScheme.error,
                      tooltip: 'حذف',
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('مصروف'),
                    icon: Icon(Icons.arrow_downward_rounded),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('دخل'),
                    icon: Icon(Icons.arrow_upward_rounded),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (set) => _switchType(set.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
                decoration: InputDecoration(
                  labelText: 'المبلغ (${widget.state.currency.symbol})',
                  prefixIcon: Icon(Icons.payments_rounded, color: accent),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'أدخل المبلغ';
                  }
                  final parsed =
                      double.tryParse(val.replaceAll(',', '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'أدخل مبلغاً صحيحاً أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              if (isExpense)
                Wrap(
                  spacing: 8,
                  children: [50, 100, 200, 500, 1000]
                      .map(
                        (v) => ActionChip(
                          label: Text('$v'),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            _amountController.text = '$v';
                          },
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: isExpense
                      ? 'اسم المصروف (مثال: سوبر ماركت، كهرباء)'
                      : 'مصدر الدخل (مثال: راتب، مكافأة)',
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'أدخل وصفاً للمعاملة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text(
                'الفئة',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final selected = cat.id == _categoryId;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _categoryId = cat.id);
                    },
                    avatar: Icon(
                      cat.icon,
                      size: 18,
                      color: selected ? Colors.white : cat.color,
                    ),
                    label: Text(cat.name),
                    selectedColor: cat.color,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(formatDateFull(_date)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  prefixIcon: const Icon(Icons.notes_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  widget.existing != null ? 'حفظ التعديلات' : 'حفظ المعاملة',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
