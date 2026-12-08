import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Halaman Analitik: ringkasan per periode + donut pengeluaran per kategori
class AnalyticsPage extends StatefulWidget {
  final List<Transaction> transactions;

  const AnalyticsPage({super.key, required this.transactions});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String _mode = 'month'; // month | year | all
  DateTime _period = DateTime(DateTime.now().year, DateTime.now().month);

  bool _inPeriod(DateTime d) {
    switch (_mode) {
      case 'month':
        return d.year == _period.year && d.month == _period.month;
      case 'year':
        return d.year == _period.year;
      default:
        return true;
    }
  }

  void _shift(int step) {
    setState(() {
      _period = _mode == 'month'
          ? DateTime(_period.year, _period.month + step)
          : DateTime(_period.year + step, _period.month);
    });
  }

  String get _periodLabel {
    if (_mode == 'month') return formatMonthYear(_period);
    if (_mode == 'year') return '${_period.year}';
    return 'Semua Waktu';
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.transactions.where((t) => _inPeriod(t.date)).toList();
    final income =
        list.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final expense =
        list.where((t) => !t.isIncome).fold(0.0, (s, t) => s + t.amount);

    // Total pengeluaran per kategori
    final byCategory = <String, double>{};
    for (final t in list.where((t) => !t.isIncome)) {
      byCategory[t.category] = (byCategory[t.category] ?? 0) + t.amount;
    }
    final slices = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'month', label: Text('Bulan')),
              ButtonSegment(value: 'year', label: Text('Tahun')),
              ButtonSegment(value: 'all', label: Text('Semua')),
            ],
            selected: {_mode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: _mode == 'all' ? null : () => _shift(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                _periodLabel,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              onPressed: _mode == 'all' ? null : () => _shift(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Ringkasan
        _section(
          title: 'Ringkasan',
          child: Column(
            children: [
              _summaryRow(Icons.arrow_upward, 'Pemasukan', income,
                  AppColors.income),
              _summaryRow(Icons.arrow_downward, 'Pengeluaran', expense,
                  AppColors.expense),
              const Divider(),
              _summaryRow(Icons.account_balance_wallet, 'Saldo',
                  income - expense, AppColors.primary,
                  bold: true),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Donut chart
        _section(
          title: 'Pengeluaran per Kategori',
          child: slices.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada pengeluaran di periode ini',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : Row(
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CustomPaint(
                        painter: _DonutPainter(
                          values: [for (final s in slices) s.value],
                          colors: [
                            for (final s in slices)
                              categoryOf(s.key, 'expense').color
                          ],
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: FittedBox(
                              child: Text(
                                formatRupiah(expense),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          for (final s in slices)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 6,
                                    backgroundColor:
                                        categoryOf(s.key, 'expense').color,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(s.key)),
                                  Text(
                                    '${(s.value / expense * 100).round()}%',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, double value, Color color,
      {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Text(
            formatRupiah(value),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: bold ? 18 : 15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Donut chart sederhana tanpa package tambahan
class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total == 0) return;

    const stroke = 22.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = colors[i];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.values != values || old.colors != colors;
}
