import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// 1800000 -> "Rp 1.800.000"
String formatRupiah(double value) => _rupiah.format(value);

const List<String> kBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const List<String> _bulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "20 Nov 2026"
String formatDate(DateTime d) =>
    '${d.day} ${_bulanSingkat[d.month - 1]} ${d.year}';

/// "November 2026"
String formatMonthYear(DateTime d) => '${kBulan[d.month - 1]} ${d.year}';

/// "Hari ini, 10.30" / "Kemarin, 12.15" / "20 Nov 2026"
String formatRelative(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  final time = '${_two(d.hour)}.${_two(d.minute)}';
  if (diff == 0) return 'Hari ini, $time';
  if (diff == 1) return 'Kemarin, $time';
  return formatDate(d);
}
