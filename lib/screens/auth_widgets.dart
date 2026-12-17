import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';

/// Gaya kolom isian halaman Masuk/Daftar (bulat, krem, garis 2px) seperti auth.css.
InputDecoration authInput(String hint, {String? error, Widget? suffix}) {
  OutlineInputBorder garis(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: c, width: 2),
  );
  return InputDecoration(
    hintText: hint,
    errorText: error,
    suffixIcon: suffix,
    filled: true,
    fillColor: inputAuthBg,
    hintStyle: const TextStyle(color: Color(0xFF9A8F6A), fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
    enabledBorder: garis(inputAuthGaris),
    focusedBorder: garis(coklat),
    errorBorder: garis(merah),
    focusedErrorBorder: garis(merah),
  );
}

/// Kerangka halaman autentikasi: pita cokelat berisi logo + kartu form di bawahnya.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.judul,
    required this.deskripsi,
    required this.children,
    this.tombolKembali = false,
    this.aksiAtas,
  });

  final String judul;
  final String deskripsi;
  final List<Widget> children;
  final bool tombolKembali;
  final Widget? aksiAtas;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEEB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: coklat,
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: [
                    if (tombolKembali)
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                    const Logo(),
                    const Spacer(),
                    if (aksiAtas != null) aksiAtas!,
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 30, 26, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: gelap,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      deskripsi,
                      style: const TextStyle(fontSize: 14, color: abuTeks),
                    ),
                    const SizedBox(height: 22),
                    ...children,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TombolAuth extends StatelessWidget {
  const TombolAuth(
    this.label, {
    super.key,
    required this.onTap,
    this.memuat = false,
    this.garisan = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool memuat;
  final bool garisan;

  @override
  Widget build(BuildContext context) {
    final bentuk = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    final isi = memuat
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Colors.white,
            ),
          )
        : Text(label);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: garisan
          ? OutlinedButton(
              onPressed: memuat ? null : onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: coklat,
                side: const BorderSide(color: coklat, width: 2),
                shape: bentuk,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              child: Text(label),
            )
          : FilledButton(
              onPressed: memuat ? null : onTap,
              style: FilledButton.styleFrom(shape: bentuk),
              child: isi,
            ),
    );
  }
}

/// Garis pemisah "—— Atau ——".
class PemisahAtau extends StatelessWidget {
  const PemisahAtau({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: inputAuthGaris)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('Atau', style: TextStyle(color: abuTeks)),
          ),
          Expanded(child: Divider(color: inputAuthGaris)),
        ],
      ),
    );
  }
}

Widget labelKolom(String teks) => Padding(
  padding: const EdgeInsets.only(bottom: 6, left: 4, top: 12),
  child: Text(
    teks,
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 13.5,
      color: gelap,
    ),
  ),
);

/// Tampilkan pesan error umum di atas form, kecuali error itu sudah tampil di kolomnya.
Widget? pesanError(String? pesan) =>
    pesan == null ? null : PesanBox(pesan, jenis: JenisPesan.error);
