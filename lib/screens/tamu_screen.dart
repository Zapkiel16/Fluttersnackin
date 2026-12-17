import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/models.dart';
import '../state/app_scope.dart';
import 'auth_widgets.dart';

class TamuScreen extends StatefulWidget {
  const TamuScreen({super.key});

  @override
  State<TamuScreen> createState() => _TamuScreenState();
}

class _TamuScreenState extends State<TamuScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _hp = TextEditingController();
  Map<String, String> _errors = {};
  bool _memuat = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _hp.dispose();
    super.dispose();
  }

  Future<void> _lanjut() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    final hp = rapikanHp(_hp.text);

    final lokal = <String, String>{};
    if (_nama.text.trim().isEmpty) lokal['nama'] = 'Nama lengkap wajib diisi.';
    if (!emailValid(_email.text.trim())) {
      lokal['email'] = 'Format email tidak valid.';
    }
    if (!hpValid(hp)) {
      lokal['no_hp'] = 'Nomor HP tidak valid. Contoh: 0812-3456-7890.';
    }
    setState(() => _errors = lokal);
    if (lokal.isNotEmpty) return;

    setState(() => _memuat = true);
    await app.masukSebagaiTamu(
      Tamu(
        nama: _nama.text.trim(),
        email: _email.text.trim().toLowerCase(),
        noHp: hp,
      ),
    );
    nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      judul: 'Isi Biodata Anda',
      deskripsi: 'Masuk sebagai tamu, tanpa perlu membuat akun',
      tombolKembali: true,
      children: [
        labelKolom('Nama Lengkap'),
        TextField(
          controller: _nama,
          textCapitalization: TextCapitalization.words,
          decoration: authInput('Nama lengkap kamu', error: _errors['nama']),
        ),
        labelKolom('Email'),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: authInput('nama@email.com', error: _errors['email']),
        ),
        labelKolom('Nomor HP'),
        TextField(
          controller: _hp,
          keyboardType: TextInputType.phone,
          decoration: authInput('0812-3456-7890', error: _errors['no_hp']),
        ),
        const SizedBox(height: 24),
        TombolAuth('Lanjut Belanja', onTap: _lanjut, memuat: _memuat),
      ],
    );
  }
}
