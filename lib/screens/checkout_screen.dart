import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'keranjang_screen.dart';
import 'status_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _metode = 'QRIS';
  bool _memuat = false;
  String? _error;

  Future<void> _bayar() async {
    final app = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final transaksi = await app.checkout(_metode);
      if (!mounted) return;
      nav.pushReplacement(
        MaterialPageRoute(
          builder: (_) => StatusScreen(transaksi: transaksi, baru: true),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _memuat = false);
      if (e.tidakLogin) {
        nav.popUntil((r) => r.isFirst);
      } else if (e.status == 422) {
        // Stok kurang / kode promo salah: kembali ke keranjang membawa pesannya, seperti di web.
        nav.pop(e.pesan);
      } else {
        setState(() => _error = e.pesan);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = 'Terjadi kesalahan saat memproses checkout.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = app.terpilih;

    return Scaffold(
      appBar: const SnackAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TombolKembali('Kembali ke keranjang'),
          const Text(
            'Checkout',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
          KartuKrem(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan Kamu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Atas nama ${app.namaPemesan}',
                  style: const TextStyle(color: abuTeks, fontSize: 13),
                ),
                const SizedBox(height: 10),
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: ProdukGambar(i.produk.gambar),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i.jumlah}x ${i.produk.nama}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                              if (i.catatan.isNotEmpty)
                                Text(
                                  'Catatan: ${i.catatan}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: abuTeks,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          rp(i.subtotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          KartuKrem(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Metode Pembayaran',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Metode(
                        'QRIS',
                        Icons.qr_code_2,
                        _metode == 'QRIS',
                        () => setState(() => _metode = 'QRIS'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Metode(
                        'Cash',
                        Icons.payments_outlined,
                        _metode == 'Cash',
                        () => setState(() => _metode = 'Cash'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const RingkasanBelanja(judul: 'Rincian Pembayaran'),
          const SizedBox(height: 14),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _memuat || items.isEmpty ? null : _bayar,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _memuat
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Colors.white,
                      ),
                    )
                  : Text('Checkout · ${rp(app.totalTagihan)}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metode extends StatelessWidget {
  const _Metode(this.label, this.ikon, this.aktif, this.onTap);

  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: aktif ? coklat : kremInput,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: aktif ? coklat : const Color(0xFFD8CBA0),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(ikon, color: aktif ? Colors.white : gelap),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: aktif ? Colors.white : gelap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
