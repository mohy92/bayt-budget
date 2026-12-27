const List<String> arabicMonths = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const List<String> arabicWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

String formatMonthYear(DateTime date) {
  return '${arabicMonths[date.month - 1]} ${date.year}';
}

String formatDateShort(DateTime date) {
  return '${date.day} ${arabicMonths[date.month - 1]}';
}

String formatDateFull(DateTime date) {
  final weekday = arabicWeekdays[date.weekday - 1];
  return '$weekday، ${date.day} ${arabicMonths[date.month - 1]} ${date.year}';
}

String formatDateRelative(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = today.difference(target).inDays;
  if (diff == 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  return formatDateFull(date);
}

String formatAmount(double amount) {
  final isNegative = amount < 0;
  final absVal = amount.abs();
  final fixed = absVal == absVal.roundToDouble()
      ? absVal.toStringAsFixed(0)
      : absVal.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buffer = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    final posFromRight = intPart.length - i;
    buffer.write(intPart[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write(',');
    }
  }
  final formatted =
      parts.length > 1 ? '${buffer.toString()}.${parts[1]}' : buffer.toString();
  return isNegative ? '-$formatted' : formatted;
}

String monthKey(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}';
}
