import 'package:flutter/material.dart';

/// Model data transaksi.
/// type: 'income' (pemasukan) | 'expense' (pengeluaran)
class Transaction {
  final int id;
  final String title;
  final String category;
  final double amount;
  final String type;
  final DateTime date;
  final String note;

  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
  });

  bool get isIncome => type == 'income';

  Transaction copyWith({
    int? id,
    String? title,
    String? category,
    double? amount,
    String? type,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  // Disiapkan untuk Modul 7 (SQLite)
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'type': type,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
        id: map['id'] as int,
        title: map['title'] as String,
        category: map['category'] as String,
        amount: (map['amount'] as num).toDouble(),
        type: map['type'] as String,
        date: DateTime.parse(map['date'] as String),
        note: (map['note'] as String?) ?? '',
      );
}

/// Daftar kategori beserta ikon & warnanya.
class TxCategory {
  final String name;
  final IconData icon;
  final Color color;

  const TxCategory(this.name, this.icon, this.color);
}

const List<TxCategory> kIncomeCategories = [
  TxCategory('Gaji', Icons.account_balance_wallet, Color(0xFF22C55E)),
  TxCategory('Freelance', Icons.work, Color(0xFFF59E0B)),
  TxCategory('Hadiah', Icons.card_giftcard, Color(0xFFEC4899)),
  TxCategory('Lainnya', Icons.more_horiz, Color(0xFF64748B)),
];

const List<TxCategory> kExpenseCategories = [
  TxCategory('Belanja', Icons.shopping_cart, Color(0xFF2563EB)),
  TxCategory('Makan', Icons.restaurant, Color(0xFFEF4444)),
  TxCategory('Transport', Icons.directions_bus, Color(0xFFF59E0B)),
  TxCategory('Lainnya', Icons.more_horiz, Color(0xFF8B5CF6)),
];

TxCategory categoryOf(String name, String type) {
  final list = type == 'income' ? kIncomeCategories : kExpenseCategories;
  return list.firstWhere((c) => c.name == name, orElse: () => list.last);
}
