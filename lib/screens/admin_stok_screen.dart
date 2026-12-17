import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'auth_widgets.dart';

/// Kelola Stok & Produk (admin/stok.blade.php).
class AdminStokScreen extends StatefulWidget {
  const AdminStokScreen({super.key});

  @override
  State<AdminStokScreen> createState() => _AdminStokScreenState();
}

class _AdminStokScreenState extends State<AdminStokScreen> {
  RingkasanAdmin _ringkasan = const RingkasanAdmin();
  List<Produk> _produk = [];
  bool _memuat = true;
  String? _error;
  String? _sukses;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final app = AppScope.read(context);
    setState(() => _memuat = true);
    try {
      final (r, p) = await app.api.adminProduk();
      if (mounted) {
        setState(() {
          _ringkasan = r;
          _produk = p;
          _error = null;
          _memuat = false;
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.tidakLogin) {
        Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }
      if (e.status == 0 || e.status >= 500) {
        setState(() {
          _produk = [];
          _error = null;
          _memuat = true;
        });
      } else {
        setState(() {
          _error = e.pesan;
          _memuat = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _produk = [];
        _error = null;
        _memuat = true;
      });
    }
  }

  /// Jalankan aksi admin, tampilkan hasilnya, lalu muat ulang daftar.
  Future<void> _jalankan(Future<void> Function() aksi, String berhasil) async {
    try {
      await aksi();
      if (!mounted) return;
      setState(() {
        _sukses = berhasil;
        _error = null;
      });
      AppScope.of(context).muatProduk();
      await _muat();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.pesan;
          _sukses = null;
        });
      }
    }
  }

  Future<void> _form([Produk? p]) async {
    final berhasil = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ProdukFormScreen(produk: p)),
    );
    if (berhasil != null && mounted) {
      setState(() {
        _sukses = berhasil;
        _error = null;
      });
      AppScope.of(context).muatProduk();
      _muat();
    }
  }

  Future<void> _hapus(Produk p) async {
    final api = AppScope.of(context).api;
    final ya = await konfirmasi(
      context,
      judul: 'Hapus produk?',
      isi: 'Hapus "${p.nama}"? Tindakan ini tidak bisa dibatalkan.',
      ya: 'Hapus',
    );
    if (ya) {
      await _jalankan(() => api.adminHapus(p.id), 'Produk berhasil dihapus.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: const SnackAppBar(admin: true),
      body: RefreshIndicator(
        color: coklat,
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const TombolKembali('Kembali ke toko'),
            const Text(
              'Kelola Stok & Produk',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Halo, ${app.namaPemesan}. Atur produk dan stok di sini.',
              style: const TextStyle(color: abuTeks),
            ),
            const SizedBox(height: 14),
            if (_sukses != null) PesanBox(_sukses!, jenis: JenisPesan.sukses),
            if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.1,
              children: [
                _Ringkas('Jumlah Produk', '${_ringkasan.jumlahProduk}', gelap),
                _Ringkas('Total Stok', '${_ringkasan.totalStok}', hijau),
                _Ringkas('Stok Menipis', '${_ringkasan.jumlahMenipis}', oranye),
                _Ringkas('Stok Habis', '${_ringkasan.jumlahHabis}', merah),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Produk'),
              ),
            ),
            const SizedBox(height: 14),
            if (_memuat && _produk.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: coklat)),
              ),
            if (!_memuat && _produk.isEmpty && _error == null)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'Belum ada produk.',
                    style: TextStyle(color: abuTeks),
                  ),
                ),
              ),
            for (final p in _produk) ...[
              _BarisProduk(
                key: ValueKey('${p.id}-${p.stok}'),
                produk: p,
                onSimpanStok: (n) => _jalankan(
                  () => app.api.adminUbahStok(p.id, n),
                  'Stok ${p.nama} diperbarui.',
                ),
                onEdit: () => _form(p),
                onHapus: () => _hapus(p),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _Ringkas extends StatelessWidget {
  const _Ringkas(this.label, this.nilai, this.warna);

  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: kremKartu,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: abuTeks,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisProduk extends StatefulWidget {
  const _BarisProduk({
    super.key,
    required this.produk,
    required this.onSimpanStok,
    required this.onEdit,
    required this.onHapus,
  });

  final Produk produk;
  final ValueChanged<int> onSimpanStok;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  State<_BarisProduk> createState() => _BarisProdukState();
}

class _BarisProdukState extends State<_BarisProduk> {
  late final _stok = TextEditingController(text: '${widget.produk.stok}');

  @override
  void dispose() {
    _stok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    final (label, bg, fg) = p.stok == 0
        ? ('Habis', merahMuda, merah)
        : p.stok <= 5
        ? ('Menipis', const Color(0xFFFFE9C2), const Color(0xFF8A5200))
        : ('Aman', hijauMuda, hijauTua);
    return KartuKrem(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: ProdukGambar(p.gambar),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID ${p.id} · ${p.kategoriLabel}',
                      style: const TextStyle(fontSize: 12, color: abuTeks),
                    ),
                    Text(
                      rp(p.harga),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: coklat,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _stok,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: kremInput,
                    labelText: 'Stok',
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  final n = int.tryParse(_stok.text.trim());
                  if (n == null || n < 0) {
                    tampilkanSnack(
                      context,
                      'Stok harus berupa angka 0 atau lebih.',
                    );
                    return;
                  }
                  widget.onSimpanStok(n);
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Simpan'),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit',
                onPressed: widget.onEdit,
                icon: const Icon(Icons.edit_outlined, color: coklat),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: widget.onHapus,
                icon: const Icon(Icons.delete_outline, color: merah),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Form tambah / edit produk. Pop dengan pesan sukses kalau berhasil disimpan.
class ProdukFormScreen extends StatefulWidget {
  const ProdukFormScreen({super.key, this.produk});

  final Produk? produk;

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  late final _nama = TextEditingController(text: widget.produk?.nama ?? '');
  late final _harga = TextEditingController(
    text: widget.produk == null ? '' : '${widget.produk!.harga}',
  );
  late final _stok = TextEditingController(
    text: widget.produk == null ? '' : '${widget.produk!.stok}',
  );
  late final _deskripsi = TextEditingController(
    text: widget.produk?.deskripsi ?? '',
  );
  late String _kategori = widget.produk?.kategori ?? 'snack';
  String? _pathGambar;
  bool _memuat = false;
  String? _error;
  Map<String, String> _errors = {};

  bool get _edit => widget.produk != null;

  @override
  void dispose() {
    for (final c in [_nama, _harga, _stok, _deskripsi]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pilihGambar() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file != null) setState(() => _pathGambar = file.path);
  }

  Future<void> _simpan() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);

    final lokal = <String, String>{};
    if (_nama.text.trim().isEmpty) lokal['nama'] = 'Nama produk wajib diisi.';
    if (int.tryParse(_harga.text.trim()) == null) {
      lokal['harga'] = 'Harga harus berupa angka.';
    }
    if (int.tryParse(_stok.text.trim()) == null) {
      lokal['stok'] = 'Stok harus berupa angka.';
    }
    setState(() {
      _errors = lokal;
      _error = null;
    });
    if (lokal.isNotEmpty) return;

    setState(() => _memuat = true);
    try {
      await app.api.adminSimpanProduk(
        id: widget.produk?.id,
        nama: _nama.text.trim(),
        kategori: _kategori,
        harga: int.parse(_harga.text.trim()),
        stok: int.parse(_stok.text.trim()),
        deskripsi: _deskripsi.text.trim(),
        pathGambar: _pathGambar,
      );
      nav.pop(
        _edit ? 'Produk berhasil diperbarui.' : 'Produk berhasil ditambahkan.',
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _errors = e.errors;
          _error = e.errors.isEmpty ? e.pesan : null;
          _memuat = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SnackAppBar(admin: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TombolKembali('Kembali'),
          Text(
            _edit ? 'Edit Produk' : 'Tambah Produk',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
          KartuKrem(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _pilihGambar,
                  child: Container(
                    height: 170,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: garisKartu, width: 2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _pathGambar != null
                        ? Image.file(File(_pathGambar!), fit: BoxFit.cover)
                        : (widget.produk?.gambar != null
                              ? ProdukGambar(widget.produk!.gambar)
                              : const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 38,
                                        color: abuTeks,
                                      ),
                                      Text(
                                        'Pilih gambar',
                                        style: TextStyle(color: abuTeks),
                                      ),
                                    ],
                                  ),
                                )),
                  ),
                ),
                if (_errors['gambar'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      _errors['gambar']!,
                      style: const TextStyle(color: merah, fontSize: 12),
                    ),
                  ),
                labelKolom('Nama Produk'),
                TextField(
                  controller: _nama,
                  decoration: authInput(
                    'Contoh: Keripik Pisang',
                    error: _errors['nama'],
                  ),
                ),
                labelKolom('Kategori'),
                Row(
                  children: [
                    Expanded(
                      child: _PilihKategori(
                        'Makanan Ringan',
                        _kategori == 'snack',
                        () => setState(() => _kategori = 'snack'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PilihKategori(
                        'Minuman',
                        _kategori == 'drink',
                        () => setState(() => _kategori = 'drink'),
                      ),
                    ),
                  ],
                ),
                labelKolom('Harga (Rp)'),
                TextField(
                  controller: _harga,
                  keyboardType: TextInputType.number,
                  decoration: authInput('5000', error: _errors['harga']),
                ),
                labelKolom('Stok'),
                TextField(
                  controller: _stok,
                  keyboardType: TextInputType.number,
                  decoration: authInput('20', error: _errors['stok']),
                ),
                labelKolom('Deskripsi (opsional)'),
                TextField(
                  controller: _deskripsi,
                  maxLines: 3,
                  decoration: authInput(
                    'Ceritakan produknya…',
                    error: _errors['deskripsi'],
                  ).copyWith(contentPadding: const EdgeInsets.all(18)),
                ),
                const SizedBox(height: 22),
                TombolAuth(
                  _edit ? 'Simpan Perubahan' : 'Tambah Produk',
                  onTap: _simpan,
                  memuat: _memuat,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PilihKategori extends StatelessWidget {
  const _PilihKategori(this.label, this.aktif, this.onTap);

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? gelapKategori : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gelapKategori, width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: aktif ? Colors.white : gelapKategori,
          ),
        ),
      ),
    );
  }
}
