
import 'package:flutter/material.dart';

import '../widgets/common.dart';
import 'theme.dart';

class SnackPageTransitionsBuilder extends PageTransitionsBuilder {
  const SnackPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final transisi = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return AnimatedBuilder(
      animation: transisi,
      builder: (context, _) {
        final nilai = transisi.value;
        final opacitySplash = (1 - nilai).clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: transisi,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.025, 0.015),
                  end: Offset.zero,
                ).animate(transisi),
                child: child,
              ),
            ),
            if (opacitySplash > 0)
              IgnorePointer(
                child: Opacity(
                  opacity: opacitySplash,
                  child: const SnackLoadingSplash(),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Tampilan splash loading saat transisi halaman.
class SnackLoadingSplash extends StatelessWidget {
  const SnackLoadingSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: krem,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoIkon(
              ukuran: 86,
              radius: 24,
              padding: 15,
            ),
            SizedBox(height: 18),
            Text(
              'SnackinAja',
              style: TextStyle(
                color: coklat,
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'SNACK & DRINK',
              style: TextStyle(
                color: abuTeks,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: coklat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
