import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'keranjang_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.produk});

  final Produk produk;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Produk _p = widget.produk;
  int _jumlah = 1;
  bool _masukKeranjang = false;

  @override
  void initState() {
    super.initState();
    _segarkan();
  }

  /// Ambil data terbaru (terutama stok) dari server.
  Future<void> _segarkan() async {
    try {
      final baru = await AppScope.read(context).api.produkDetail(_p.id);
      if (mounted) setState(() => _p = baru);
    } on ApiException {
      // pakai data yang sudah ada
    }
  }

  @override
  Widget build(BuildContext context) {
    final maks = _p.stok < AppState.jumlahMaks ? _p.stok : AppState.jumlahMaks;
    final habis = _p.stok <= 0;
    final app = AppScope.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF0),
      appBar: const SnackAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TombolKembali('Kembali ke menu'),
          Text(
            'Home / ${_p.kategoriLabel} / ${_p.nama}',
            style: const TextStyle(fontSize: 12, color: abuTeks),
          ),
          const SizedBox(height: 12),
          if (_masukKeranjang)
            PesanBox(
              '${_p.nama} masuk keranjang.',
              jenis: JenisPesan.sukses,
              aksi: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const KeranjangScreen()),
                ),
                child: const Text(
                  'Lihat',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: hijauTua,
                  ),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ProdukGambar(_p.gambar, tinggi: 260),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: gelapKategori,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _p.kategoriLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _p.nama,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: Color(0xFF3B2919),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  rp(_p.harga),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: coklatNavbar,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  habis ? 'Stok habis' : 'Tersedia · Stok: ${_p.stok}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: habis ? merah : hijau,
                  ),
                ),
                if ((_p.barcode ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code_2_rounded,
                        size: 16,
                        color: abuTeks,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Barcode: ${_p.barcode}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: abuTeks,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                const Text(
                  'Deskripsi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  _p.deskripsi.isEmpty
                      ? 'Belum ada deskripsi untuk produk ini.'
                      : _p.deskripsi,
                  style: const TextStyle(
                    height: 1.55,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Jumlah',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Stepper2(
                      nilai: habis ? 0 : _jumlah.clamp(1, maks),
                      onKurang: habis || _jumlah <= 1
                          ? null
                          : () => setState(() => _jumlah--),
                      onTambah: habis || _jumlah >= maks
                          ? null
                          : () => setState(() => _jumlah++),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: coklatNavbar,
                    ),
                    onPressed: habis
                        ? null
                        : () {
                            app.tambahKeKeranjang(_p, _jumlah.clamp(1, maks));
                            setState(() => _masukKeranjang = true);
                          },
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: Text(habis ? 'Stok Habis' : 'Tambah ke Keranjang'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
