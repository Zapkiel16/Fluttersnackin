import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';

/// Loading utama untuk isi halaman saat data sedang dimuat.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.pesan = 'Menyiapkan halaman...',
    this.backgroundColor,
  });

  final String pesan;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: backgroundColor ?? krem,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Logo(warna: coklat, ukuran: 28),
            const SizedBox(height: 28),
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: coklat,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: coklat,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading overlay untuk proses yang berlangsung di atas halaman.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.pesan = 'Mohon tunggu...',
  });

  final Widget child;
  final bool isLoading;
  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: true,
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.25),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    decoration: BoxDecoration(
                      color: krem,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Logo(warna: coklat, ukuran: 22),
                        const SizedBox(height: 20),
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: coklat,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          pesan,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: coklat,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
