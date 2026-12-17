import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';

class LogoutScreen extends StatefulWidget {
  const LogoutScreen({super.key});

  @override
  State<LogoutScreen> createState() => _LogoutScreenState();
}

class _LogoutScreenState extends State<LogoutScreen> {
  bool _memuat = false;

  Future<void> _keluar() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() => _memuat = true);
    await app.keluar();
    nav.popUntil((r) => r.isFirst); // root otomatis kembali ke halaman Masuk
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: const SnackAppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: KartuKrem(
            padding: const EdgeInsets.all(26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('👋', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 8),
                const Text(
                  'Keluar dari akun?',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  app.sudahMasukAkun
                      ? 'Kamu akan keluar dari akun ${app.namaPemesan}. Keranjang di HP ini ikut dikosongkan.'
                      : 'Biodata tamu dan keranjang di HP ini akan dihapus.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: abuTeks),
                ),
                const SizedBox(height: 22),
                TombolAuth('Ya, keluar', onTap: _keluar, memuat: _memuat),
                const SizedBox(height: 10),
                TombolAuth(
                  'Batal',
                  garisan: true,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
