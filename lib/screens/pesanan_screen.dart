import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'status_screen.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  List<Transaksi>? _daftar;
  String? _error;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final app = AppScope.read(context);
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final hasil = await app.muatPesanan();
      if (mounted) {
        setState(() {
          _daftar = hasil;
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
          _daftar = null;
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
        _daftar = null;
        _error = null;
        _memuat = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SnackAppBar(),
      body: RefreshIndicator(
        color: coklat,
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const TombolKembali('Kembali ke menu'),
            const Text(
              'Pesanan Saya',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Riwayat semua pesananmu.',
              style: TextStyle(color: abuTeks),
            ),
            const SizedBox(height: 14),
            if (_memuat && _daftar == null)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator(color: coklat)),
              ),
            if (_error != null) PesanBox(_error!, jenis: JenisPesan.error),
            if (_daftar != null && _daftar!.isEmpty)
              KartuKrem(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const Text('🧾', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    const Text(
                      'Belum ada pesanan.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                      child: const Text('Mulai belanja'),
                    ),
                  ],
                ),
              ),
            for (final t in _daftar ?? const <Transaksi>[]) ...[
              _KartuPesanan(t),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _KartuPesanan extends StatelessWidget {
  const _KartuPesanan(this.t);

  final Transaksi t;

  @override
  Widget build(BuildContext context) {
    final pertama = t.items.isEmpty ? '-' : t.items.first.nama;
    final lain = t.items.length - 1;
    return InkWell(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => StatusScreen(transaksi: t))),
      borderRadius: BorderRadius.circular(22),
      child: KartuKrem(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan #${t.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusPill(t.status, t.labelStatus),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              t.dibuatLabel,
              style: const TextStyle(fontSize: 12, color: abuTeks),
            ),
            const SizedBox(height: 10),
            Text(
              lain > 0 ? '$pertama dan $lain produk lainnya' : pertama,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${t.totalBarang} barang · ${t.metode}',
                    style: const TextStyle(color: abuTeks, fontSize: 13),
                  ),
                ),
                Text(
                  rp(t.totalTagihan),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: coklat,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
