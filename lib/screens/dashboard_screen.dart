import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'detail_screen.dart';
import 'keranjang_screen.dart';
import 'scan_produk_screen.dart';

/// Halaman utama (dashboard.blade.php): pencarian, kategori, banner, daftar produk.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _cari = TextEditingController();
  String _kata = '';
  String? _kategori; // null = semua

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  List<Produk> _filter(List<Produk> semua, String kategori) {
    final kueri = _kata.toLowerCase();
    return semua.where((p) {
      if (p.kategori != kategori) return false;
      if (kueri.isEmpty) return true;
      return p.nama.toLowerCase().contains(kueri) ||
          (p.barcode ?? '').toLowerCase().contains(kueri);
    }).toList();
  }

  Future<void> _bukaScanner() async {
    final produk = await Navigator.of(context).push<Produk>(
      MaterialPageRoute(builder: (_) => const ScanProdukScreen()),
    );
    if (!mounted || produk == null) return;
    await _tampilkanHasilScan(produk);
  }

  Future<void> _tampilkanHasilScan(Produk p) async {
    final app = AppScope.read(context);
    final habis = p.stok <= 0;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: krem,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD2C49A),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Produk Terdeteksi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: abuTeks,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 78,
                      height: 78,
                      child: ProdukGambar(p.gambar),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.nama,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rp(p.harga),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: coklatNavbar,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          habis ? 'Stok habis' : 'Tersedia · Stok: ${p.stok}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: habis ? merah : hijau,
                          ),
                        ),
                        if ((p.barcode ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Barcode: ${p.barcode}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: abuTeks,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(produk: p),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: const BorderSide(color: coklat, width: 1.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Buka Detail',
                        style: TextStyle(
                          color: coklat,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: habis
                          ? null
                          : () {
                              app.tambahKeKeranjang(p, 1);
                              Navigator.pop(sheetContext);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text('${p.nama} masuk keranjang.'),
                                    action: SnackBarAction(
                                      label: 'Lihat',
                                      textColor: logoPeach,
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const KeranjangScreen(),
                                            ),
                                          ),
                                    ),
                                  ),
                                );
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: coklatNavbar,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add_shopping_cart, size: 19),
                      label: Text(habis ? 'Stok Habis' : '+ Keranjang'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snack = _filter(app.produk, 'snack');
    final drink = _filter(app.produk, 'drink');
    final tampilSnack = _kategori == null || _kategori == 'snack';
    final tampilDrink = _kategori == null || _kategori == 'drink';
    final kosong =
        (!tampilSnack || snack.isEmpty) && (!tampilDrink || drink.isEmpty);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEF0),
      appBar: const SnackAppBar(),
      body: RefreshIndicator(
        color: coklat,
        onRefresh: app.muatProduk,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cari,
                    onChanged: (v) => setState(() => _kata = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'Cari jajanan…',
                      prefixIcon: const Icon(Icons.search, color: abuTeks),
                      suffixIcon: _kata.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => setState(() {
                                _cari.clear();
                                _kata = '';
                              }),
                            ),
                      filled: true,
                      fillColor: inputAuthBg,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: inputAuthGaris,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: coklat, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 52,
                  height: 52,
                  child: Tooltip(
                    message: 'Scan QR / Barcode Produk',
                    child: Material(
                      color: coklat,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _bukaScanner,
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _KategoriTombol(
                    'Semua Produk',
                    _kategori == null,
                    () => setState(() => _kategori = null),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KategoriTombol(
                    'Makanan Ringan',
                    _kategori == 'snack',
                    () => setState(() => _kategori = 'snack'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KategoriTombol(
                    'Minuman',
                    _kategori == 'drink',
                    () => setState(() => _kategori = 'drink'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _BannerPromo(),
            const SizedBox(height: 18),
            if ((app.memuatProduk || app.terputusServer) && app.produk.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: coklat)),
              )
            else ...[
              if (tampilSnack && snack.isNotEmpty)
                _Bagian(
                  'Makanan Ringan',
                  snack,
                  aktif: _kategori == 'snack',
                  onLihat: () => setState(() => _kategori = 'snack'),
                ),
              if (tampilDrink && drink.isNotEmpty)
                _Bagian(
                  'Minuman',
                  drink,
                  aktif: _kategori == 'drink',
                  onLihat: () => setState(() => _kategori = 'drink'),
                ),
              if (kosong)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Jajanan yang kamu cari belum ada.',
                      style: TextStyle(color: abuTeks),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KategoriTombol extends StatelessWidget {
  const _KategoriTombol(this.label, this.aktif, this.onTap);

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: aktif ? gelapKategori : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFF4B3624), width: 2.5),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: aktif ? Colors.white : gelapKategori,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}

class _BannerPromo extends StatefulWidget {
  const _BannerPromo();

  @override
  State<_BannerPromo> createState() => _BannerPromoState();
}

class _BannerPromoState extends State<_BannerPromo> {
  static const _gambarBanner = [
    'assets/images/banner/banner_1.jpg',
    'assets/images/banner/banner_2.jpg',
    'assets/images/banner/banner_3.jpg',
  ];

  final _pc = PageController();
  Timer? _timer;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _mulaiAutoSlide();
  }

  void _mulaiAutoSlide() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pc.hasClients) return;
      _ke(_i + 1, restartTimer: false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _ke(int n, {bool restartTimer = true}) {
    if (restartTimer) _mulaiAutoSlide();
    _pc.animateToPage(
      (n + _gambarBanner.length) % _gambarBanner.length,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5C2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF34291F), width: 2.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11.5),
            child: AspectRatio(
              aspectRatio: 1024 / 341,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _pc,
                    itemCount: _gambarBanner.length,
                    onPageChanged: (v) {
                      setState(() => _i = v);
                      _mulaiAutoSlide();
                    },
                    itemBuilder: (context, index) => Image.asset(
                      _gambarBanner[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    left: 6,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _Panah(Icons.chevron_left, () => _ke(_i - 1)),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _Panah(Icons.chevron_right, () => _ke(_i + 1)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var n = 0; n < _gambarBanner.length; n++)
              GestureDetector(
                onTap: () => _ke(n),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: n == _i ? 18 : 9,
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: n == _i ? gelapKategori : const Color(0xFFD8CBA0),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Panah extends StatelessWidget {
  const _Panah(this.ikon, this.onTap);

  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xCC432A14),
      ),
      child: Icon(ikon, color: Colors.white, size: 22),
    ),
  );
}

class _Bagian extends StatelessWidget {
  const _Bagian(
    this.judul,
    this.produk, {
    required this.aktif,
    required this.onLihat,
  });

  final String judul;
  final List<Produk> produk;
  final bool aktif;
  final VoidCallback onLihat;

  @override
  Widget build(BuildContext context) {
    // Saat satu kategori dipilih tampil semua; di beranda cuma 4 produk pertama per kategori.
    final tampil = aktif ? produk : produk.take(4).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3B2919),
                  ),
                ),
              ),
              if (!aktif && produk.length > 4)
                GestureDetector(
                  onTap: onLihat,
                  child: const Text(
                    'Lihat semua',
                    style: TextStyle(
                      color: coklatNavbar,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tampil.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (_, i) => KartuProduk(tampil[i]),
          ),
        ],
      ),
    );
  }
}

class KartuProduk extends StatelessWidget {
  const KartuProduk(this.p, {super.key});

  final Produk p;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => DetailScreen(produk: p))),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFEF0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: garisKartu, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: garisKartu, width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProdukGambar(p.gambar),
                    if (p.stok == 0)
                      Container(
                        color: const Color(0x99000000),
                        alignment: Alignment.center,
                        child: const Text(
                          'Habis',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              p.nama,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: Color(0xFF3B2919),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              rp(p.harga),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: coklatNavbar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
