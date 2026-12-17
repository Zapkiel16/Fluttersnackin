import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';
import 'daftar_screen.dart';
import 'lupa_screen.dart';
import 'tamu_screen.dart';

class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _akun = TextEditingController();
  final _password = TextEditingController();
  bool _lihat = false;
  bool _memuat = false;
  String? _error;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _akun.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final app = AppScope.of(context);
    setState(() {
      _error = null;
      _errors = {};
    });
    if (_akun.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Email/nomor HP dan password wajib diisi.');
      return;
    }
    setState(() => _memuat = true);
    try {
      await app.masuk(_akun.text.trim(), _password.text);
      // MaterialApp otomatis pindah ke dashboard karena AppState berubah.
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.pesan;
          _errors = e.errors;
        });
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _aturServer() async {
    final app = AppScope.of(context);
    final c = TextEditingController(text: app.baseUrl);
    String? hasil;
    bool uji = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setD) => AlertDialog(
          backgroundColor: krem,
          title: const Text(
            'Alamat Server',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hosting: $defaultBaseUrl\nLokal PC: http://127.0.0.1:8010',
                style: TextStyle(fontSize: 12.5, color: abuTeks),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: c,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: authInput(defaultBaseUrl),
              ),
              if (hasil != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    hasil!,
                    style: TextStyle(
                      color: hasil!.startsWith('✓') ? hijauTua : merah,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: uji
                  ? null
                  : () {
                      c.text = defaultBaseUrl;
                      setD(() => hasil = null);
                    },
              child: const Text('Default'),
            ),
            TextButton(
              onPressed: uji
                  ? null
                  : () async {
                      setD(() => uji = true);
                      await app.ubahBaseUrl(c.text);
                      try {
                        await app.api.ping();
                        hasil = '✓ Terhubung ke server.';
                      } on ApiException catch (e) {
                        hasil = e.pesan;
                      }
                      setD(() => uji = false);
                    },
              child: Text(uji ? 'Menguji…' : 'Tes koneksi'),
            ),
            FilledButton(
              onPressed: () async {
                await app.ubahBaseUrl(c.text);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                app.muatProduk();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    c.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AuthShell(
      judul: 'Masuk ke Akun',
      deskripsi: 'Lihat semua menu yang ada disini',
      aksiAtas: IconButton(
        tooltip: 'Alamat server',
        onPressed: _aturServer,
        icon: const Icon(Icons.settings_outlined, color: Colors.white),
      ),
      children: [
        if (app.pesanMulai != null)
          PesanBox(app.pesanMulai!, jenis: JenisPesan.info),
        if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
        labelKolom('Email'),
        TextField(
          controller: _akun,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: authInput(
            'Masukkan email',
            error: _errors['akun'],
          ),
        ),
        labelKolom('Password'),
        TextField(
          controller: _password,
          obscureText: !_lihat,
          onSubmitted: (_) => _masuk(),
          decoration: authInput(
            'Masukkan password',
            error: _errors['password'],
            suffix: IconButton(
              onPressed: () => setState(() => _lihat = !_lihat),
              icon: Icon(
                _lihat
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: abuTeks,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LupaScreen())),
            child: const Text(
              'Lupa password?',
              style: TextStyle(color: coklat, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        TombolAuth('Masuk', onTap: _masuk, memuat: _memuat),
        const PemisahAtau(),
        TombolAuth(
          'Masuk sebagai tamu',
          garisan: true,
          onTap: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const TamuScreen())),
        ),
        const SizedBox(height: 18),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Belum punya akun? '),
              GestureDetector(
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const DaftarScreen())),
                child: const Text(
                  'Daftar Sekarang',
                  style: TextStyle(color: coklat, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
