import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_tile.dart';

/// Daftar transaksi + filter + edit/hapus (Modul 5 & 6)
class TransactionsPage extends StatefulWidget {
  final List<Transaction> transactions; // sudah terurut terbaru
  final ValueChanged<Transaction> onEdit;
  final ValueChanged<Transaction> onDelete;

  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _filter = 'all'; // all | income | expense

  @override
  Widget build(BuildContext context) {
    final filtered = widget.transactions
        .where((t) => _filter == 'all' || t.type == _filter)
        .toList();

    // Kelompokkan per bulan
    final groups = <String, List<Transaction>>{};
    for (final t in filtered) {
      groups.putIfAbsent(formatMonthYear(t.date), () => []).add(t);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              _chip('all', 'Semua', AppColors.primary),
              const SizedBox(width: 8),
              _chip('income', 'Pemasukan', AppColors.income),
              const SizedBox(width: 8),
              _chip('expense', 'Pengeluaran', AppColors.expense),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada transaksi',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final entry in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Column(
                            children: [
                              for (final t in entry.value)
                                TransactionTile(
                                  transaction: t,
                                  onTap: () => widget.onEdit(t),
                                  onEdit: () => widget.onEdit(t),
                                  onDelete: () => widget.onDelete(t),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _chip(String value, String label, Color color) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: color,
      backgroundColor: color.withValues(alpha: 0.08),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : color,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}
