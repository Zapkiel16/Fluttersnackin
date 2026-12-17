import 'package:flutter/material.dart';

import '../core/format.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';

class LupaScreen extends StatefulWidget {
  const LupaScreen({super.key});

  @override
  State<LupaScreen> createState() => _LupaScreenState();
}

class _LupaScreenState extends State<LupaScreen> {
  final _email = TextEditingController();
  bool _memuat = false;
  String? _error;
  String? _sukses;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final app = AppScope.of(context);
    final email = _email.text.trim();
    if (!emailValid(email)) {
      setState(() {
        _error = 'Format email tidak valid.';
        _sukses = null;
      });
      return;
    }
    setState(() {
      _memuat = true;
      _error = null;
      _sukses = null;
    });
    try {
      final pesan = await app.api.lupaPassword(email);
      if (mounted) setState(() => _sukses = pesan);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      judul: 'Lupa Password',
      deskripsi:
          'Masukkan email akunmu, kami kirim link untuk atur ulang password',
      tombolKembali: true,
      children: [
        if (_sukses != null) PesanBox(_sukses!, jenis: JenisPesan.sukses),
        if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
        labelKolom('Email'),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: authInput('nama@email.com'),
        ),
        const SizedBox(height: 24),
        TombolAuth('Kirim Link Reset', onTap: _kirim, memuat: _memuat),
      ],
    );
  }
}
