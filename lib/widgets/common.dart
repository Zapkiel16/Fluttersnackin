import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../screens/admin_stok_screen.dart';
import '../screens/keranjang_screen.dart';
import '../screens/logout_screen.dart';
import '../screens/pesanan_screen.dart';
import '../screens/profil_screen.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';

void tampilkanSnack(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
}

/// Ikon logo SnackinAja dengan latar #A65510 (opsional berbentuk lingkaran/kotak membulat).
class LogoIkon extends StatelessWidget {
  const LogoIkon({
    super.key,
    this.ukuran = 82,
    this.radius = 24,
    this.lingkaran = false,
    this.padding = 14,
  });

  final double ukuran;
  final double radius;
  final bool lingkaran;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: coklat,
        shape: lingkaran ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: lingkaran ? null : BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: coklat.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
    );
  }
}

/// Logo "SnackinAja / SNACK & DRINK" seperti di header web.
class Logo extends StatelessWidget {
  const Logo({
    super.key,
    this.warna = logoPeach,
    this.ukuran = 22,
    this.tampilkanIkon = true,
  });

  final Color warna;
  final double ukuran;
  final bool tampilkanIkon;

  @override
  Widget build(BuildContext context) {
    final ikonUkuran = ukuran + 10;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tampilkanIkon) ...[
          if (warna == coklat)
            LogoIkon(
              ukuran: ikonUkuran,
              radius: 10,
              padding: 5,
            )
          else
            Image.asset(
              'assets/images/logo.png',
              width: ikonUkuran,
              height: ikonUkuran,
              fit: BoxFit.contain,
            ),
          const SizedBox(width: 8),
        ],
        Column(
          crossAxisAlignment:
              tampilkanIkon ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SnackinAja',
              style: TextStyle(
                color: warna,
                fontSize: ukuran,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            Text(
              'SNACK & DRINK',
              style: TextStyle(
                color: warna,
                fontSize: ukuran * 0.38,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Avatar profil pengguna: foto lokal -> foto URL server -> huruf awal / ikon default.
class AvatarProfil extends StatelessWidget {
  const AvatarProfil({
    super.key,
    required this.app,
    this.radius = 30,
    this.pakaiIkonDefault = false,
  });

  final AppState app;
  final double radius;
  final bool pakaiIkonDefault;

  Widget _fallback() {
    if (pakaiIkonDefault) {
      return Icon(Icons.account_circle_outlined, size: radius * 2);
    }

    final nama = app.namaPemesan;
    return CircleAvatar(
      radius: radius,
      backgroundColor: coklat,
      child: Text(
        nama.isEmpty ? '?' : nama.substring(0, 1).toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.85,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = app.fotoProfilBytes;
    final url = app.user?.fotoUrl?.trim();
    final diameter = radius * 2;

    if (bytes != null && bytes.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(),
          ),
        ),
      );
    }

    if (url != null && url.isNotEmpty) {
      final altUrl = url.contains('/storage/')
          ? url.replaceFirst('/storage/', '/')
          : null;
      return ClipOval(
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: Image.network(
            url,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : _fallback(),
            errorBuilder: (_, __, ___) {
              if (altUrl != null && altUrl != url) {
                return Image.network(
                  altUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _fallback(),
                );
              }
              return _fallback();
            },
          ),
        ),
      );
    }

    return _fallback();
  }
}

/// Header cokelat: logo, ikon keranjang (dengan jumlah), dan menu akun.
class SnackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SnackAppBar({super.key, this.admin = false});

  /// Mode admin: tanpa keranjang, logo "SnackinAja Admin".
  final bool admin;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: GestureDetector(
        onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
        child: const Logo(),
      ),
      actions: [
        if (!admin)
          IconButton(
            tooltip: 'Keranjang',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const KeranjangScreen())),
            icon: Badge(
              isLabelVisible: app.jumlahDiKeranjang > 0,
              label: Text('${app.jumlahDiKeranjang}'),
              backgroundColor: const Color(0xFFE5A03B),
              textColor: gelap,
              child: const Icon(Icons.shopping_cart_outlined, size: 28),
            ),
          ),
        PopupMenuButton<String>(
          tooltip: 'Akun',
          icon: AvatarProfil(
            app: app,
            radius: 15,
            pakaiIkonDefault: true,
          ),
          color: krem,
          onSelected: (v) {
            final nav = Navigator.of(context);
            switch (v) {
              case 'profil':
                nav.push(
                  MaterialPageRoute(builder: (_) => const ProfilScreen()),
                );
              case 'stok':
                nav.push(
                  MaterialPageRoute(builder: (_) => const AdminStokScreen()),
                );
              case 'pesanan':
                nav.push(
                  MaterialPageRoute(builder: (_) => const PesananScreen()),
                );
              case 'keluar':
                nav.push(
                  MaterialPageRoute(builder: (_) => const LogoutScreen()),
                );
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              enabled: false,
              child: Text(
                app.namaPemesan.isEmpty ? 'Tamu' : app.namaPemesan,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: gelap,
                ),
              ),
            ),
            if (app.sudahMasukAkun)
              const PopupMenuItem(value: 'profil', child: Text('Profil Saya')),
            if (app.isAdmin)
              const PopupMenuItem(
                value: 'stok',
                child: Text('Kelola Stok & Produk'),
              ),
            const PopupMenuItem(value: 'pesanan', child: Text('Pesanan Saya')),
            const PopupMenuItem(
              value: 'keluar',
              child: Text('Keluar', style: TextStyle(color: merah)),
            ),
          ],
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}

enum JenisPesan { sukses, error, info }

/// Kotak pemberitahuan (hijau = berhasil, merah = gagal, kuning = info).
class PesanBox extends StatelessWidget {
  const PesanBox(
    this.teks, {
    super.key,
    this.jenis = JenisPesan.info,
    this.aksi,
  });

  final String teks;
  final JenisPesan jenis;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, garis) = switch (jenis) {
      JenisPesan.sukses => (hijauMuda, hijauTua, const Color(0xFFB9DDA3)),
      JenisPesan.error => (
        merahMuda,
        const Color(0xFF8A1F1F),
        const Color(0xFFE8A3A3),
      ),
      JenisPesan.info => (
        const Color(0xFFFFF3CD),
        const Color(0xFF7A5A00),
        const Color(0xFFEBD27A),
      ),
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: garis),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              teks,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
          if (aksi != null) aksi!,
        ],
      ),
    );
  }
}

/// Gambar produk dari server; kalau belum ada, tampil kotak "Foto Produk".
class ProdukGambar extends StatelessWidget {
  const ProdukGambar(
    this.url, {
    super.key,
    this.tinggi,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double? tinggi;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final kosong = Container(
      height: tinggi,
      color: const Color(0xFFF3EFD0),
      alignment: Alignment.center,
      child: const Text(
        'Foto\nProduk',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: abuTeks,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    if (url == null || url!.isEmpty) return kosong;
    return Image.network(
      url!,
      height: tinggi,
      width: double.infinity,
      fit: fit,
      errorBuilder: (_, __, ___) => kosong,
      loadingBuilder: (c, child, p) => p == null
          ? child
          : Container(height: tinggi, color: const Color(0xFFF3EFD0)),
    );
  }
}

/// Tombol "← Kembali" seperti di halaman web.
class TombolKembali extends StatelessWidget {
  const TombolKembali(this.label, {super.key, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap ?? () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_rounded, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        style: TextButton.styleFrom(
          foregroundColor: coklat,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, this.label, {super.key});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'dibayar' => (hijauMuda, hijauTua),
      'dibatalkan' => (merahMuda, merah),
      _ => (const Color(0xFFFFE9C2), const Color(0xFF8A5200)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// Kartu krem dengan sudut membulat (gaya halaman keranjang/checkout web).
class KartuKrem extends StatelessWidget {
  const KartuKrem({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.warna = kremKartu,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

/// Stepper jumlah:  [−] 2 [+]
class Stepper2 extends StatelessWidget {
  const Stepper2({
    super.key,
    required this.nilai,
    required this.onKurang,
    required this.onTambah,
  });

  final int nilai;
  final VoidCallback? onKurang;
  final VoidCallback? onTambah;

  @override
  Widget build(BuildContext context) {
    Widget tombol(IconData ikon, VoidCallback? aksi) => InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: aksi == null ? kremInput : coklat,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          ikon,
          size: 18,
          color: aksi == null ? abuTeks : Colors.white,
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tombol(Icons.remove, onKurang),
        SizedBox(
          width: 42,
          child: Text(
            '$nilai',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        tombol(Icons.add, onTambah),
      ],
    );
  }
}

/// Dialog konfirmasi. Mengembalikan true kalau pengguna menekan tombol utama.
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  String ya = 'Ya',
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: krem,
      title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ya)),
      ],
    ),
  );
  return hasil ?? false;
}
