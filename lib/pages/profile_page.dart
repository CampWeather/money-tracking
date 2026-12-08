import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

// Data pengguna — ubah di sini
const String kUserName = 'Rilo Zidane Afrianta Tambunan';
const String kUserFirstName = 'Rilo';
const String kUserNrp = '5053251048';
const String kUserPhoto = 'assets/images/profile.jpg';

/// Halaman Profil / Pengaturan
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _soon(BuildContext context, String fitur) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$fitur akan tersedia di modul berikutnya')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundImage: AssetImage(kUserPhoto),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kUserName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'NRP $kUserNrp',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              _menu(Icons.sell_outlined, 'Kategori Transaksi',
                  () => _soon(context, 'Kategori Transaksi')),
              _menu(Icons.settings_outlined, 'Pengaturan',
                  () => _soon(context, 'Pengaturan')),
              _menu(Icons.cloud_upload_outlined, 'Backup & Ekspor',
                  () => _soon(context, 'Backup & Ekspor')),
              _menu(Icons.info_outline, 'Tentang Aplikasi', () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Money Tracker',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.primary,
                    size: 40,
                  ),
                  children: const [
                    Text('Aplikasi pencatat keuangan pribadi — '
                        'Praktikum Flutter.'),
                  ],
                );
              }),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.expense),
                title: const Text(
                  'Keluar',
                  style: TextStyle(color: AppColors.expense),
                ),
                onTap: () => _soon(context, 'Fitur keluar'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menu(IconData icon, String label, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
}
