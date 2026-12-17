import 'dart:convert';

import '../models/models.dart';

/// Mengambil ID produk dari berbagai format hasil scan QR/barcode:
/// - angka langsung pendek (<= 7 digit): "5", "#5"
/// - prefix: "produk:5", "product:5", "id:5", "snack-5"
/// - URL: ".../detail/5", ".../produk/5", "...?id=5", "...?produk_id=5"
/// - JSON: {"produk_id": 5} atau {"id": 5}
int? ekstrakIdProdukDariScan(String raw) {
  final teks = raw.trim();
  if (teks.isEmpty) return null;

  // Angka 8+ digit biasanya barcode EAN/UPC, bukan ID tabel produk.
  if (teks.length <= 7) {
    final langsung = int.tryParse(teks);
    if (langsung != null && langsung > 0) return langsung;
  }

  if (teks.startsWith('{') && teks.endsWith('}')) {
    try {
      final map = jsonDecode(teks);
      if (map is Map) {
        final rawId = map['produk_id'] ?? map['id'];
        final id = rawId is num ? rawId.toInt() : int.tryParse('$rawId');
        if (id != null && id > 0) return id;
      }
    } catch (_) {
      // Abaikan jika bukan JSON valid
    }
  }

  final uri = Uri.tryParse(teks);
  if (uri != null && (uri.hasScheme || teks.contains('/'))) {
    final dariQuery =
        uri.queryParameters['produk_id'] ?? uri.queryParameters['id'];
    if (dariQuery != null) {
      final id = int.tryParse(dariQuery);
      if (id != null && id > 0) return id;
    }

    final segmen = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    for (var i = 0; i < segmen.length - 1; i++) {
      final kunci = segmen[i].toLowerCase();
      if (kunci == 'detail' || kunci == 'produk' || kunci == 'products') {
        final id = int.tryParse(segmen[i + 1]);
        if (id != null && id > 0) return id;
      }
    }
    if (segmen.isNotEmpty) {
      final idAkhir = int.tryParse(segmen.last);
      if (idAkhir != null && idAkhir > 0) return idAkhir;
    }
  }

  final polaPrefix = RegExp(
    r'^(?:#|id\s*[:=]\s*|produk\s*[:=-]\s*|product\s*[:=-]\s*|snack\s*[:=-]\s*)(\d+)$',
    caseSensitive: false,
  );
  final cocok = polaPrefix.firstMatch(teks);
  if (cocok != null) {
    final id = int.tryParse(cocok.group(1)!);
    if (id != null && id > 0) return id;
  }

  return null;
}

String _normalisasiDigitBarcode(String kode) {
  final hanyaDigit = kode.replaceAll(RegExp(r'\s+'), '');
  if (!RegExp(r'^\d+$').hasMatch(hanyaDigit)) return '';
  return hanyaDigit.replaceFirst(RegExp(r'^0+'), '');
}

/// Mencari produk yang paling cocok dari hasil scan QR/barcode.
Produk? cariProdukDariScan(List<Produk> daftar, String raw) {
  final teks = raw.trim();
  if (teks.isEmpty || daftar.isEmpty) return null;

  final teksLower = teks.toLowerCase();
  for (final p in daftar) {
    final bc = p.barcode?.trim().toLowerCase();
    if (bc != null && bc.isNotEmpty && bc == teksLower) {
      return p;
    }
  }

  // Menyamakan UPC-A (12 digit, mis. 060410066300) dengan EAN-13 (0060410066300).
  final digitScan = _normalisasiDigitBarcode(teks);
  if (digitScan.length >= 8) {
    for (final p in daftar) {
      final bc = p.barcode?.trim();
      if (bc == null || bc.isEmpty) continue;
      final digitProduk = _normalisasiDigitBarcode(bc);
      if (digitProduk.length >= 8 && digitProduk == digitScan) {
        return p;
      }
    }
  }

  final id = ekstrakIdProdukDariScan(teks);
  if (id != null) {
    for (final p in daftar) {
      if (p.id == id) return p;
    }
  }

  var kueri = teks;
  if (teks.startsWith('{') && teks.endsWith('}')) {
    try {
      final map = jsonDecode(teks);
      if (map is Map && map['nama'] != null) {
        kueri = '${map['nama']}'.trim();
      }
    } catch (_) {}
  }

  final lower = kueri.toLowerCase();
  for (final p in daftar) {
    if (p.nama.toLowerCase() == lower) return p;
  }

  final parsial = daftar
      .where((p) => p.nama.toLowerCase().contains(lower))
      .toList();
  if (parsial.length == 1) return parsial.first;

  return null;
}
