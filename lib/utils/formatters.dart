String _two(int n) => n.toString().padLeft(2, '0');

/// 120000 -> "120.000đ"
String formatPrice(int price) {
  final digits = price.toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return '$groupedđ';
}

/// "09:30"
String formatTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// "05/01/2026"
String formatDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// "T2 05/01", chủ nhật là "CN"
String formatDay(DateTime d) {
  final weekday = d.weekday == DateTime.sunday ? 'CN' : 'T${d.weekday + 1}';
  return '$weekday ${_two(d.day)}/${_two(d.month)}';
}
