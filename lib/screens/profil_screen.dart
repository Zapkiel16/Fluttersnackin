import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late final TextEditingController _nama;
  late final TextEditingController _email;
  late final TextEditingController _hp;
  bool _memuat = false;
  bool _memuatFoto = false;
  String? _sukses;
  String? _error;
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    final u = AppScope.read(context).user;
    _nama = TextEditingController(text: u?.nama ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _hp = TextEditingController(text: u?.noHp ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _hp.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto(ImageSource sumber) async {
    final app = AppScope.read(context);
    setState(() {
      _memuatFoto = true;
      _error = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: sumber,
        maxWidth: 512,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await app.simpanFotoProfil(bytes);
      if (mounted) {
        setState(() => _sukses = 'Foto profil berhasil diperbarui.');
      }
    } on PlatformException catch (e) {
      if (mounted) {
        setState(
          () => _error = e.message ?? 'Tidak bisa mengakses kamera atau galeri.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal memuat foto profil.');
      }
    } finally {
      if (mounted) setState(() => _memuatFoto = false);
    }
  }

  Future<void> _bukaPilihanFoto() async {
    final app = AppScope.read(context);
    final punyaFoto = app.fotoProfilBytes != null;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: krem,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD2C49A),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Foto Profil',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: coklat),
                title: const Text(
                  'Ambil Foto dari Kamera',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pilihFoto(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: coklat),
                title: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pilihFoto(ImageSource.gallery);
                },
              ),
              if (punyaFoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: merah),
                  title: const Text(
                    'Hapus Foto Profil',
                    style: TextStyle(fontWeight: FontWeight.w600, color: merah),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await app.hapusFotoProfil();
                    if (mounted) {
                      setState(() => _sukses = 'Foto profil dihapus.');
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    final app = AppScope.of(context);
    final lokal = <String, String>{};
    if (_nama.text.trim().isEmpty) lokal['name'] = 'Nama wajib diisi.';
    if (!emailValid(_email.text.trim())) {
      lokal['email'] = 'Format email tidak valid.';
    }
    if (!hpValid(rapikanHp(_hp.text))) {
      lokal['no_hp'] = 'Nomor HP harus diawali 08 dan berisi 10–14 angka.';
    }
    setState(() {
      _errors = lokal;
      _sukses = null;
      _error = null;
    });
    if (lokal.isNotEmpty) return;

    setState(() => _memuat = true);
    try {
      final pesan = await app.perbaruiProfil(
        nama: _nama.text.trim(),
        email: _email.text.trim(),
        noHp: rapikanHp(_hp.text),
      );
      if (mounted) setState(() => _sukses = pesan);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _errors = e.errors;
          _error = e.errors.isEmpty ? e.pesan : null;
        });
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final u = app.user;
    if (u == null) {
      return const Scaffold(
        appBar: SnackAppBar(),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Silakan masuk ke akun terlebih dahulu untuk melihat dan mengedit profil.',
              textAlign: TextAlign.center,
              style: TextStyle(color: abuTeks, fontSize: 14),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: const SnackAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TombolKembali('Kembali ke toko'),
          const Text(
            'Profil Saya',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola foto dan data akunmu di sini.',
            style: TextStyle(color: abuTeks),
          ),
          const SizedBox(height: 14),
          KartuKrem(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _memuatFoto ? null : _bukaPilihanFoto,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarProfil(app: app, radius: 36),
                      if (_memuatFoto)
                        const Positioned.fill(
                          child: CircleAvatar(
                            backgroundColor: Color(0x88000000),
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: gelapKategori,
                            shape: BoxShape.circle,
                            border: Border.all(color: kremKartu, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: u.isAdmin ? gelapKategori : kremInput,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          u.isAdmin ? 'Administrator' : 'Pengguna',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: u.isAdmin ? Colors.white : gelap,
                          ),
                        ),
                      ),
                      Text(
                        u.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: abuTeks),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _memuatFoto ? null : _bukaPilihanFoto,
                        child: const Text(
                          'Ubah foto profil',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: coklat,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          KartuKrem(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Akun',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                if (_sukses != null)
                  PesanBox(_sukses!, jenis: JenisPesan.sukses),
                if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
                labelKolom('Nama Lengkap'),
                TextField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration: authInput('Nama lengkap', error: _errors['name']),
                ),
                labelKolom('Email'),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: authInput(
                    'nama@email.com',
                    error: _errors['email'],
                  ),
                ),
                labelKolom('Nomor HP'),
                TextField(
                  controller: _hp,
                  keyboardType: TextInputType.phone,
                  decoration: authInput(
                    '0812-3456-7890',
                    error: _errors['no_hp'],
                  ),
                ),
                const SizedBox(height: 20),
                TombolAuth('Simpan Perubahan', onTap: _simpan, memuat: _memuat),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
