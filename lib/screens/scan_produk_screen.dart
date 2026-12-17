import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/scan_helper.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_client.dart';
import '../state/app_scope.dart';

/// Halaman kamera untuk memindai QR code atau barcode produk.
class ScanProdukScreen extends StatefulWidget {
  const ScanProdukScreen({super.key});

  @override
  State<ScanProdukScreen> createState() => _ScanProdukScreenState();
}

class _ScanProdukScreenState extends State<ScanProdukScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 500,
    cameraResolution: const Size(1280, 720),
    autoZoom: true,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.code93,
      BarcodeFormat.itf14,
      BarcodeFormat.qrCode,
    ],
  );

  bool _sedangProses = false;
  String? _kodeTerakhir;
  DateTime? _waktuTerakhir;
  String? _pesanInfo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = AppScope.read(context);
      if (app.produk.isEmpty && !app.memuatProduk) {
        app.muatProduk();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saatTerdeteksi(BarcodeCapture capture) async {
    if (_sedangProses || !mounted) return;
    for (final barcode in capture.barcodes) {
      final nilai = (barcode.rawValue ?? barcode.displayValue ?? '').trim();
      if (nilai.isEmpty) continue;
      await _prosesKode(nilai);
      return;
    }
  }

  Future<void> _prosesKode(String nilai, {bool paksa = false}) async {
    final sekarang = DateTime.now();
    if (!paksa &&
        _kodeTerakhir == nilai &&
        _waktuTerakhir != null &&
        sekarang.difference(_waktuTerakhir!).inMilliseconds < 1800) {
      return;
    }

    _kodeTerakhir = nilai;
    _waktuTerakhir = sekarang;
    _sedangProses = true;

    try {
      final app = AppScope.read(context);
      var produk = cariProdukDariScan(app.produk, nilai);

      if (produk == null) {
        final id = ekstrakIdProdukDariScan(nilai);
        if (id != null) {
          try {
            produk = await app.api.produkDetail(id);
          } on ApiException {
            // Produk dengan ID tersebut tidak ditemukan
          }
        }
      }

      if (!mounted) return;

      if (produk != null) {
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop<Produk>(produk);
        return;
      }

      HapticFeedback.lightImpact();
      setState(() {
        _pesanInfo =
            'Barcode "$nilai" belum terdaftar di produk. Arahkan ke barcode lain.';
      });
    } finally {
      _sedangProses = false;
    }
  }

  Future<void> _inputManual() async {
    final c = TextEditingController();
    final kode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: krem,
        title: const Text(
          'Masukkan Kode Barcode',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            hintText: 'Contoh: 8992761122331',
            filled: true,
            fillColor: kremInput,
            border: OutlineInputBorder(borderSide: BorderSide.none),
          ),
          onSubmitted: (v) => Navigator.pop(dialogContext, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, c.text.trim()),
            child: const Text('Cari'),
          ),
        ],
      ),
    );
    c.dispose();

    if (kode != null && kode.isNotEmpty && mounted) {
      await _prosesKode(kode, paksa: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final jumlahBarcode = app.produk
        .where((p) => (p.barcode ?? '').trim().isNotEmpty)
        .length;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: coklat,
        foregroundColor: Colors.white,
        title: const Text(
          'Scan Barcode Produk',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              final torch = state.torchState;
              if (torch == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final nyala = torch == TorchState.on;
              return IconButton(
                tooltip: nyala ? 'Matikan lampu' : 'Nyalakan lampu',
                onPressed: state.isRunning ? _controller.toggleTorch : null,
                icon: Icon(
                  nyala ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                ),
              );
            },
          ),
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              final jumlahKamera = state.availableCameras;
              if (jumlahKamera != null && jumlahKamera < 2) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: 'Ganti kamera',
                onPressed: state.isRunning ? _controller.switchCamera : null,
                icon: const Icon(Icons.cameraswitch_outlined),
              );
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            tapToFocus: true,
            onDetect: _saatTerdeteksi,
            overlayBuilder: (context, constraints) =>
                _OverlayBingkaiScan(ukuranArea: constraints.biggest),
            errorBuilder: (context, error) => _TampilanErrorKamera(
              error: error,
              onCobaLagi: () => _controller.start(),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                decoration: BoxDecoration(
                  color: gelap.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _pesanInfo ??
                          'Arahkan kamera ke barcode kemasan produk (ketuk layar untuk fokus)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _pesanInfo != null ? logoPeach : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      jumlahBarcode > 0
                          ? '$jumlahBarcode produk memiliki barcode siap dipindai.'
                          : 'Memuat daftar barcode produk…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _inputManual,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: logoPeach,
                          side: BorderSide(
                            color: logoPeach.withValues(alpha: 0.65),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                        label: const Text('Ketik Barcode Manual'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayBingkaiScan extends StatelessWidget {
  const _OverlayBingkaiScan({required this.ukuranArea});

  final Size ukuranArea;

  @override
  Widget build(BuildContext context) {
    final sisiPendek = ukuranArea.shortestSide;
    final lebarKotak = (sisiPendek * 0.78).clamp(240.0, 340.0);
    final tinggiKotak = (lebarKotak * 0.62).clamp(150.0, 220.0);

    return IgnorePointer(
      child: CustomPaint(
        size: ukuranArea,
        painter: _BingkaiPainter(
          lebarKotak: lebarKotak,
          tinggiKotak: tinggiKotak,
        ),
      ),
    );
  }
}

class _BingkaiPainter extends CustomPainter {
  const _BingkaiPainter({
    required this.lebarKotak,
    required this.tinggiKotak,
  });

  final double lebarKotak;
  final double tinggiKotak;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 42);
    final rect = Rect.fromCenter(
      center: center,
      width: lebarKotak,
      height: tinggiKotak,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    final latar = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      latar,
      Paint()..color = Colors.black.withValues(alpha: 0.52),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final sudutPaint = Paint()
      ..color = const Color(0xFFFFD9C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const panjang = 28.0;
    // Kiri atas
    canvas.drawLine(
      rect.topLeft + const Offset(0, panjang),
      rect.topLeft + const Offset(0, 14),
      sudutPaint,
    );
    canvas.drawLine(
      rect.topLeft + const Offset(14, 0),
      rect.topLeft + const Offset(panjang, 0),
      sudutPaint,
    );
    // Kanan atas
    canvas.drawLine(
      rect.topRight + const Offset(-panjang, 0),
      rect.topRight + const Offset(-14, 0),
      sudutPaint,
    );
    canvas.drawLine(
      rect.topRight + const Offset(0, 14),
      rect.topRight + const Offset(0, panjang),
      sudutPaint,
    );
    // Kiri bawah
    canvas.drawLine(
      rect.bottomLeft + const Offset(0, -panjang),
      rect.bottomLeft + const Offset(0, -14),
      sudutPaint,
    );
    canvas.drawLine(
      rect.bottomLeft + const Offset(14, 0),
      rect.bottomLeft + const Offset(panjang, 0),
      sudutPaint,
    );
    // Kanan bawah
    canvas.drawLine(
      rect.bottomRight + const Offset(-panjang, 0),
      rect.bottomRight + const Offset(-14, 0),
      sudutPaint,
    );
    canvas.drawLine(
      rect.bottomRight + const Offset(0, -14),
      rect.bottomRight + const Offset(0, -panjang),
      sudutPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BingkaiPainter oldDelegate) =>
      oldDelegate.lebarKotak != lebarKotak ||
      oldDelegate.tinggiKotak != tinggiKotak;
}

class _TampilanErrorKamera extends StatelessWidget {
  const _TampilanErrorKamera({
    required this.error,
    required this.onCobaLagi,
  });

  final MobileScannerException error;
  final VoidCallback onCobaLagi;

  String get _pesan {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Izin kamera ditolak. Aktifkan izin kamera di pengaturan HP agar bisa scan produk.';
      case MobileScannerErrorCode.unsupported:
        return 'Perangkat ini tidak mendukung pemindai kamera.';
      default:
        return 'Kamera tidak bisa dibuka (${error.errorCode.name}).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: gelap,
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              color: logoPeach,
              size: 52,
            ),
            const SizedBox(height: 14),
            Text(
              _pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
