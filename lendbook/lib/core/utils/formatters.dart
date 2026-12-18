DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
String formatDate(DateTime d) {
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day.$month.${d.year}';
}
String pluralDays(int n) {
  final last = n % 10;
  final lastTwo = n % 100;
  if (last == 1 && lastTwo != 11) return 'день';
  if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) return 'дні';
  return 'днів';
}