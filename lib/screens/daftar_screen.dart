import 'package:flutter/material.dart';

import '../core/format.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';

class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _hp = TextEditingController();
  final _pass = TextEditingController();
  final _konf = TextEditingController();
  bool _memuat = false;
  String? _error;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [_nama, _email, _hp, _pass, _konf]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _daftar() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);

    final lokal = <String, String>{};
    if (_nama.text.trim().isEmpty) lokal['nama'] = 'Nama lengkap wajib diisi.';
    if (!emailValid(_email.text.trim())) {
      lokal['email'] = 'Format email tidak valid.';
    }
    if (!hpValid(rapikanHp(_hp.text))) {
      lokal['no_hp'] = 'Nomor HP tidak valid. Contoh: 0812-3456-7890.';
    }
    if (_pass.text.length < 8) {
      lokal['password'] = 'Password minimal 8 karakter.';
    }
    if (_pass.text != _konf.text) {
      lokal['password_confirmation'] = 'Konfirmasi password tidak sama.';
    }
    if (lokal.isNotEmpty) {
      setState(() {
        _error = null;
        _errors = lokal;
      });
      return;
    }

    setState(() {
      _memuat = true;
      _error = null;
      _errors = {};
    });
    try {
      await app.daftar(
        nama: _nama.text.trim(),
        email: _email.text.trim(),
        noHp: rapikanHp(_hp.text),
        password: _pass.text,
        konfirmasi: _konf.text,
      );
      nav.popUntil((r) => r.isFirst); // root otomatis menampilkan dashboard
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.errors.isEmpty ? e.pesan : null;
          _errors = e.errors;
        });
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      judul: 'Buat Akun Baru',
      deskripsi: 'Daftar dulu biar belanja jajanan makin gampang',
      tombolKembali: true,
      children: [
        if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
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
        labelKolom('Password'),
        TextField(
          controller: _pass,
          obscureText: true,
          decoration: authInput(
            'Minimal 8 karakter',
            error: _errors['password'],
          ),
        ),
        labelKolom('Konfirmasi Password'),
        TextField(
          controller: _konf,
          obscureText: true,
          decoration: authInput(
            'Ulangi password',
            error: _errors['password_confirmation'],
          ),
        ),
        const SizedBox(height: 24),
        TombolAuth('Daftar', onTap: _daftar, memuat: _memuat),
      ],
    );
  }
}
