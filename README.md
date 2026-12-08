# Money Tracker (Flutter)

## Cara menjalankan
1. flutter create money_tracker   (atau New Flutter Project di Android Studio)
2. Salin isi folder ini ke project, timpa file lama:
   lib/, pubspec.yaml, assets/, test/widget_test.dart
3. flutter pub get   (atau klik "Pub get")
4. flutter run

## Struktur
lib/
  main.dart
  models/transaction.dart        -> model Transaction + kategori
  pages/main_shell.dart          -> state + CRUD (setState) + bottom nav
  pages/home_page.dart           -> Dashboard (Modul 2)
  pages/add_transaction_page.dart-> Form tambah/edit (Modul 3)
  pages/transactions_page.dart   -> Daftar + filter + edit/hapus
  pages/analytics_page.dart      -> Ringkasan + donut chart
  pages/profile_page.dart        -> Profil (data pengguna di atas file)
  widgets/                       -> balance_card, summary_card, transaction_tile
  utils/                         -> tema & format Rupiah/tanggal
