import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'profile_page.dart';

/// Modul 2 – Dashboard UI
class HomePage extends StatelessWidget {
  final List<Transaction> transactions; // sudah terurut terbaru
  final double totalIncome;
  final double totalExpense;
  final VoidCallback onSeeAll;
  final ValueChanged<Transaction> onTapTransaction;

  const HomePage({
    super.key,
    required this.transactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.onSeeAll,
    required this.onTapTransaction,
  });

  @override
  Widget build(BuildContext context) {
    final recent = transactions.take(5).toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header sapaan (menyatu dengan AppBar biru)
        Container(
          color: AppColors.primary,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 56),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $kUserFirstName! 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Kelola keuanganmu dengan lebih baik',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        // Kartu saldo menumpuk di atas header
        Transform.translate(
          offset: const Offset(0, -40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                BalanceCard(balance: totalIncome - totalExpense),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: 'Pemasukan',
                        amount: totalIncome,
                        isIncome: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        title: 'Pengeluaran',
                        amount: totalExpense,
                        isIncome: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Transaksi Terbaru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada transaksi.\nTekan tombol + untuk menambah.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                else
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          for (final t in recent)
                            TransactionTile(
                              transaction: t,
                              onTap: () => onTapTransaction(t),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
