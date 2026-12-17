import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  String? _error;

  Future<void> _checkout() async {
    final app = AppScope.of(context);
    if (app.terpilih.isEmpty) {
      setState(
        () => _error = 'Pilih minimal satu produk dulu sebelum checkout.',
      );
      return;
    }
    setState(() => _error = null);
    final hasil = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
    if (hasil != null && mounted) setState(() => _error = hasil);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      appBar: const SnackAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TombolKembali('Kembali ke menu'),
          const Text(
            'Keranjang',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih barang yang mau di-checkout sekarang.',
            style: TextStyle(color: abuTeks),
          ),
          const SizedBox(height: 14),
          if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
          if (app.keranjang.isEmpty)
            KartuKrem(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 8),
                  const Text(
                    'Keranjangmu masih kosong.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Lihat menu jajanan'),
                  ),
                ],
              ),
            )
          else ...[
            KartuKrem(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              child: CheckboxListTile(
                value: app.semuaDipilih,
                onChanged: (v) => app.pilihSemua(v ?? false),
                activeColor: coklat,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Pilih Semua (${app.jumlahDiKeranjang} produk)',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final item in app.keranjang) ...[
              _BarisKeranjang(item: item),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            const RingkasanBelanja(),
            const SizedBox(height: 14),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: app.terpilih.isEmpty ? null : _checkout,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text('Proses Checkout (${app.totalBarang})'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BarisKeranjang extends StatelessWidget {
  const _BarisKeranjang({required this.item});

  final ItemKeranjang item;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = item.produk;
    return KartuKrem(
      padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: item.dipilih,
                activeColor: coklat,
                onChanged: (v) => app.pilihItem(p.id, v ?? false),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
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
                    const SizedBox(height: 4),
                    Text(
                      rp(p.harga),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: coklatNavbar,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus',
                visualDensity: VisualDensity.compact,
                onPressed: () => app.hapusItem(p.id),
                icon: const Icon(Icons.delete_outline, color: merah),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              children: [
                Stepper2(
                  nilai: item.jumlah,
                  onKurang: item.jumlah <= 1
                      ? null
                      : () => app.ubahJumlah(p.id, -1),
                  onTambah: item.jumlah >= AppState.jumlahMaks
                      ? null
                      : () => app.ubahJumlah(p.id, 1),
                ),
                const Spacer(),
                Text(
                  rp(item.subtotal),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 10),
            child: CatatanField(
              awal: item.catatan,
              onChanged: (v) => app.setCatatan(p.id, v),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kolom "Catatan untuk penjual (opsional)", maksimal 150 huruf.
class CatatanField extends StatefulWidget {
  const CatatanField({super.key, required this.awal, required this.onChanged});

  final String awal;
  final ValueChanged<String> onChanged;

  @override
  State<CatatanField> createState() => _CatatanFieldState();
}

class _CatatanFieldState extends State<CatatanField> {
  late final _c = TextEditingController(text: widget.awal);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _c,
      maxLength: 150,
      maxLines: 1,
      onChanged: widget.onChanged,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Catatan untuk penjual (opsional)',
        counterText: '',
        isDense: true,
        filled: true,
        fillColor: kremInput,
        prefixIcon: const Icon(Icons.edit_note, size: 20, color: abuTeks),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 11,
          horizontal: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// Kotak "Ringkasan Belanja": kode promo + subtotal + diskon + total. Dipakai di keranjang dan checkout.
class RingkasanBelanja extends StatefulWidget {
  const RingkasanBelanja({super.key, this.judul = 'Ringkasan Belanja'});

  final String judul;

  @override
  State<RingkasanBelanja> createState() => _RingkasanBelanjaState();
}

class _RingkasanBelanjaState extends State<RingkasanBelanja> {
  final _kode = TextEditingController();
  bool _memuat = false;
  String? _sukses;
  String? _error;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  Future<void> _pakai() async {
    final app = AppScope.of(context);
    setState(() {
      _memuat = true;
      _sukses = null;
      _error = null;
    });
    try {
      final pesan = await app.terapkanPromo(_kode.text);
      if (mounted) {
        setState(() => _sukses = pesan);
        _kode.clear();
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final promo = app.promo;
    return KartuKrem(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.judul,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          if (_sukses != null) PesanBox(_sukses!, jenis: JenisPesan.sukses),
          if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
          if (promo == null)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _kode,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (_) => _pakai(),
                    decoration: InputDecoration(
                      hintText: 'Kode promo',
                      isDense: true,
                      filled: true,
                      fillColor: kremInput,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 13,
                        horizontal: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _memuat ? null : _pakai,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _memuat
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Terapkan',
                            style: TextStyle(fontSize: 14),
                          ),
                  ),
                ),
              ],
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: hijauMuda,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_offer_outlined,
                    size: 18,
                    color: hijauTua,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${promo.kode} · ${promo.tipe == 'persen' ? '${promo.nilai}%' : rp(promo.nilai)}',
                      style: const TextStyle(
                        color: hijauTua,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _sukses = null);
                      app.hapusPromo();
                    },
                    child: const Text(
                      'Hapus',
                      style: TextStyle(
                        color: merah,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          _baris('Subtotal (${app.totalBarang} barang)', rp(app.totalHarga)),
          if (promo != null)
            _baris('Diskon', '- ${rp(app.totalDiskon)}', warna: hijauTua),
          const Divider(height: 24, color: Color(0xFFD8CBA0)),
          _baris('Total Tagihan', rp(app.totalTagihan), tebal: true),
        ],
      ),
    );
  }

  Widget _baris(
    String kiri,
    String kanan, {
    bool tebal = false,
    Color? warna,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            kiri,
            style: TextStyle(
              fontWeight: tebal ? FontWeight.w800 : FontWeight.w500,
              fontSize: tebal ? 16 : 14,
            ),
          ),
        ),
        Text(
          kanan,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: tebal ? 18 : 14,
            color: warna,
          ),
        ),
      ],
    ),
  );
}
