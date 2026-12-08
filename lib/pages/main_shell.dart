import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_theme.dart';
import 'add_transaction_page.dart';
import 'analytics_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'transactions_page.dart';

/// Kerangka utama aplikasi: menyimpan data transaksi (state)
/// dan Bottom Navigation dengan tombol + di tengah.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0; // 0 Beranda, 1 Analitik, 2 Transaksi, 3 Profil
  late List<Transaction> _transactions;
  int _nextId = 100;

  @override
  void initState() {
    super.initState();
    _transactions = _sampleData();
  }

  // ---------------- Data contoh ----------------
  List<Transaction> _sampleData() {
    final now = DateTime.now();
    DateTime ago(int days, int h, int m) =>
        DateTime(now.year, now.month, now.day - days, h, m);

    return [
      Transaction(id: 1, title: 'Belanja Bulanan', category: 'Belanja',
          amount: 300000, type: 'expense', date: ago(0, 10, 30)),
      Transaction(id: 2, title: 'Makan Siang', category: 'Makan',
          amount: 50000, type: 'expense', date: ago(1, 12, 15)),
      Transaction(id: 3, title: 'Freelance', category: 'Freelance',
          amount: 500000, type: 'income', date: ago(2, 16, 0)),
      Transaction(id: 4, title: 'Transportasi', category: 'Transport',
          amount: 150000, type: 'expense', date: ago(3, 8, 0)),
      Transaction(id: 5, title: 'Makan Malam', category: 'Makan',
          amount: 100000, type: 'expense', date: ago(4, 19, 30)),
      Transaction(id: 6, title: 'Pulsa & Kuota', category: 'Lainnya',
          amount: 100000, type: 'expense', date: ago(5, 9, 0)),
      Transaction(id: 7, title: 'Gaji Bulanan', category: 'Gaji',
          amount: 2000000, type: 'income', date: ago(6, 9, 0),
          note: 'Gaji bulan ini'),
    ];
  }

  // ---------------- CRUD dengan setState ----------------
  List<Transaction> get _sorted =>
      [..._transactions]..sort((a, b) => b.date.compareTo(a.date));

  double get _totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get _totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  Future<void> _openForm([Transaction? existing]) async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionPage(
          initial: existing,
          newId: existing?.id ?? _nextId,
        ),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      if (existing == null) {
        _transactions.add(result);
        _nextId++;
      } else {
        final i = _transactions.indexWhere((t) => t.id == existing.id);
        if (i != -1) _transactions[i] = result;
      }
    });
    _showSnack(existing == null
        ? 'Transaksi berhasil ditambahkan'
        : 'Transaksi berhasil diperbarui');
  }

  Future<void> _delete(Transaction t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('"${t.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _transactions.removeWhere((x) => x.id == t.id));
    _showSnack('Transaksi dihapus');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final sorted = _sorted;

    final pages = [
      HomePage(
        transactions: sorted,
        totalIncome: _totalIncome,
        totalExpense: _totalExpense,
        onSeeAll: () => setState(() => _tab = 2),
        onTapTransaction: _openForm,
      ),
      AnalyticsPage(transactions: sorted),
      TransactionsPage(
        transactions: sorted,
        onEdit: _openForm,
        onDelete: _delete,
      ),
      const ProfilePage(),
    ];

    const titles = ['Money Tracker', 'Analitik', 'Daftar Transaksi', 'Profil'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tab]),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showSnack('Belum ada notifikasi baru'),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: IndexedStack(index: _tab, children: pages),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        height: 68,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _navItem(0, Icons.home, 'Beranda'),
            _navItem(1, Icons.bar_chart, 'Analitik'),
            const SizedBox(width: 64), // ruang untuk tombol +
            _navItem(2, Icons.list_alt, 'Transaksi'),
            _navItem(3, Icons.person, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tab == index;
    final color = selected ? AppColors.primary : AppColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    Widget item(int index, IconData icon, String label) => ListTile(
          leading: Icon(icon),
          title: Text(label),
          selected: _tab == index,
          onTap: () {
            Navigator.pop(context);
            setState(() => _tab = index);
          },
        );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'Money Tracker',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          item(0, Icons.home, 'Beranda'),
          item(1, Icons.bar_chart, 'Analitik'),
          item(2, Icons.list_alt, 'Transaksi'),
          item(3, Icons.person, 'Profil'),
        ],
      ),
    );
  }
}
