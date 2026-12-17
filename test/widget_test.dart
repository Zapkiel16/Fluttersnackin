import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_jajan_rev1/main.dart';

void main() {
  testWidgets('Login lalu menampilkan halaman toko', (tester) async {
    await tester.pumpWidget(const SnackApp());

    // Halaman login tampil lebih dulu.
    expect(find.text('SnackinAja'), findsOneWidget);
    expect(find.text('Masuk untuk memilih camilan favoritmu.'), findsOneWidget);

    // Login dengan akun demo user.
    await tester.enterText(find.byType(TextField).at(0), 'user@snackinaja.test');
    await tester.enterText(find.byType(TextField).at(1), 'user123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Halaman toko tampil.
    expect(find.text('SnackinAja'), findsOneWidget);
    expect(find.text('Camilan favoritmu,'), findsOneWidget);
    expect(find.text('tinggal pilih! 😋'), findsOneWidget);
    expect(find.text('Daftar Produk'), findsOneWidget);

    // Produk tersedia.
    expect(find.text('Keripik Pisang'), findsOneWidget);
    expect(find.text('Basreng Pedas'), findsOneWidget);

    // Navigasi utama (akun user tidak punya tab Stok).
    expect(find.text('Produk'), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Stok'), findsNothing);
  });

  testWidgets('Login dengan kata sandi salah menampilkan error', (tester) async {
    await tester.pumpWidget(const SnackApp());

    await tester.enterText(find.byType(TextField).at(0), 'user@snackinaja.test');
    await tester.enterText(find.byType(TextField).at(1), 'salah');
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email atau kata sandi tidak valid.'), findsOneWidget);
  });
}