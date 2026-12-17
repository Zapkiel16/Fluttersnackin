import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'pesanan_screen.dart';

/// Halaman hasil checkout / detail pesanan (checkout-status.blade.php).
class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key, required this.transaksi, this.baru = false});

  final Transaksi transaksi;
  final bool baru; // true = baru saja checkout

  @override
  Widget build(BuildContext context) {
    final t = transaksi;
    return Scaffold(
      appBar: const SnackAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!baru) const TombolKembali('Kembali ke pesanan'),
          KartuKrem(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (baru)
                  const Center(
                    child: Text('✅', style: TextStyle(fontSize: 44)),
                  ),
                Center(
                  child: Text(
                    baru ? 'Checkout Berhasil' : 'Detail Pesanan',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Transaksi #${t.id}',
                    style: const TextStyle(
                      color: abuTeks,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    t.dibuatLabel,
                    style: const TextStyle(color: abuTeks, fontSize: 12.5),
                  ),
                ),
                const SizedBox(height: 10),
                Center(child: StatusPill(t.status, t.labelStatus)),
                const Divider(height: 28, color: Color(0xFFD8CBA0)),
                for (final i in t.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i.jumlah}x ${i.nama}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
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
                const Divider(height: 28, color: Color(0xFFD8CBA0)),
                _baris('Atas nama', t.namaPemesan ?? '-'),
                _baris('Metode', t.metode),
                _baris('Total Harga', rp(t.totalHarga)),
                if (t.totalDiskon > 0)
                  _baris('Diskon', '- ${rp(t.totalDiskon)}', warna: hijauTua),
                const SizedBox(height: 4),
                _baris('Total Tagihan', rp(t.totalTagihan), tebal: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (t.status != 'dibatalkan') _Pembayaran(t),
          const SizedBox(height: 12),
          if (baru)
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PesananScreen()),
                ),
                child: const Text('Lihat semua pesanan'),
              ),
            ),
          if (baru)
            TextButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text(
                'Kembali ke menu',
                style: TextStyle(color: coklat, fontWeight: FontWeight.w700),
              ),
            ),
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

class _Pembayaran extends StatelessWidget {
  const _Pembayaran(this.t);

  final Transaksi t;

  @override
  Widget build(BuildContext context) {
    final qris = t.metode == 'QRIS';
    return KartuKrem(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            qris ? 'Bayar dengan QRIS' : 'Bayar Tunai',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            qris
                ? 'Scan kode QRIS di bawah, lalu bayar sesuai total tagihan.'
                : 'Tunjukkan nomor transaksi ini ke penjual dan bayar tunai.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: abuTeks, fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          Text(
            rp(t.totalTagihan),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: coklat,
            ),
          ),
          if (qris) ...[
            const SizedBox(height: 12),
            Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: garisKartu, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: t.qrisUrl == null
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text(
                          'Gambar QRIS belum dipasang.\nSimpan di public/images/qris.png',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: abuTeks, fontSize: 12.5),
                        ),
                      ),
                    )
                  : Image.network(
                      t.qrisUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Text('QRIS gagal dimuat')),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
