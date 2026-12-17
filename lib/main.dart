
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'core/snack_page_transitions.dart';
import 'screens/dashboard_screen.dart';
import 'screens/masuk_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SnackApp());
}

class SnackApp extends StatefulWidget {
  const SnackApp({super.key});

  @override
  State<SnackApp> createState() => _SnackAppState();
}

class _SnackAppState extends State<SnackApp> {
  late final Future<AppState> _state = _muatAwal();
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<AppState> _muatAwal() async {
    final timerSplash = Future<void>.delayed(const Duration(seconds: 3));
    final state = await AppState.buat();

    // Jika terdiskoneksi dari server saat mulai, tetap bertahan di splash loading
    // dan coba hubungkan kembali secara diam-diam tanpa memunculkan halaman error.
    while (!_disposed) {
      try {
        await state.api.ping();
        if (state.api.token != null && state.user == null) {
          await state.pulihkanSesi();
        }
        await state.muatProduk(autoRetry: false);
        break;
      } catch (_) {
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    }

    await timerSplash;
    return state;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _state,
      builder: (context, snap) {
        if (!snap.hasData) {
          return MaterialApp(
            title: 'SnackinAja',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: const _Splash(),
          );
        }

        return AppScope(
          state: snap.data!,
          child: MaterialApp(
            title: 'SnackinAja',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: const _Gerbang(),
          ),
        );
      },
    );
  }
}

/// Menentukan halaman berdasarkan status akun.
class _Gerbang extends StatelessWidget {
  const _Gerbang();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final sudahAdaPemesan = app.adaPemesan;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 650),
      reverseDuration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,

      transitionBuilder: (child, animation) {
        final transisi = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return AnimatedBuilder(
          animation: transisi,
          builder: (context, _) {
            final nilai = transisi.value;
            final opacitySplash =
                (1.0 - nilai).clamp(0.0, 1.0).toDouble();

            return Stack(
              fit: StackFit.expand,
              children: [
                FadeTransition(
                  opacity: transisi,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.02, 0.01),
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
      },

      child: sudahAdaPemesan
          ? const DashboardScreen(
              key: ValueKey('halaman-dashboard'),
            )
          : const MasukScreen(
              key: ValueKey('halaman-masuk'),
            ),
    );
  }
}

/// Splash screen awal SnackinAja.
class _Splash extends StatefulWidget {
  const _Splash();

  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: krem,
      body: Stack(
        children: [
          Positioned(
            top: -75,
            right: -65,
            child: _DekorasiLingkaran(
              ukuran: 210,
              warna: coklat.withValues(alpha: 0.07),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -70,
            child: _DekorasiLingkaran(
              ukuran: 240,
              warna: coklat.withValues(alpha: 0.07),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                Center(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const LogoIkon(
                            ukuran: 120,
                            lingkaran: true,
                            padding: 20,
                          ),
                          const SizedBox(height: 28),
                          const Logo(
                            warna: coklat,
                            ukuran: 34,
                            tampilkanIkon: false,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Temukan camilan favoritmu!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: coklat.withValues(alpha: 0.75),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 45,
                    left: 30,
                    right: 30,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: coklat,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Menyiapkan SnackinAja...',
                        style: TextStyle(
                          color: coklat.withValues(alpha: 0.75),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lingkaran dekoratif latar belakang.
class _DekorasiLingkaran extends StatelessWidget {
  const _DekorasiLingkaran({
    required this.ukuran,
    required this.warna,
  });

  final double ukuran;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: warna,
        shape: BoxShape.circle,
      ),
    );
  }
}
