import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snackinaja_flutter/core/format.dart';
import 'package:snackinaja_flutter/core/scan_helper.dart';
import 'package:snackinaja_flutter/models/models.dart';
import 'package:snackinaja_flutter/screens/profil_screen.dart';
import 'package:snackinaja_flutter/state/app_scope.dart';
import 'package:snackinaja_flutter/state/app_state.dart';

void main() {
  test('rp() memformat rupiah seperti di web', () {
    expect(rp(0), 'Rp 0');
    expect(rp(5000), 'Rp 5.000');
    expect(rp(1250000), 'Rp 1.250.000');
  });

  test('rapikanHp() menyeragamkan nomor HP', () {
    expect(rapikanHp('+62 812-3456-7890'), '081234567890');
    expect(rapikanHp('0812 3456 7890'), '081234567890');
    expect(hpValid('081234567890'), isTrue);
    expect(hpValid('12345'), isFalse);
  });

  test('Promo menghitung diskon sama dengan Laravel', () {
    const persen = Promo(kode: 'SNACK10', tipe: 'persen', nilai: 10);
    const nominal = Promo(kode: 'HEMAT5000', tipe: 'nominal', nilai: 5000);
    expect(persen.diskon(20000), 2000);
    expect(nominal.diskon(20000), 5000);
    expect(nominal.diskon(3000), 3000); // tidak boleh lebih besar dari total
  });

  test('ekstrakIdProdukDariScan membaca berbagai format kode produk', () {
    expect(ekstrakIdProdukDariScan('5'), 5);
    expect(ekstrakIdProdukDariScan('#12'), 12);
    expect(ekstrakIdProdukDariScan('produk:7'), 7);
    expect(ekstrakIdProdukDariScan('https://example.com/detail/9'), 9);
    expect(ekstrakIdProdukDariScan('http://127.0.0.1:8010/api/produk/14'), 14);
    expect(ekstrakIdProdukDariScan('{"produk_id": 21}'), 21);
    expect(ekstrakIdProdukDariScan('8992761122331'), isNull);
    expect(ekstrakIdProdukDariScan('Keripik Pisang'), isNull);
  });

  test('cariProdukDariScan menemukan produk dari ID, barcode, atau nama', () {
    const daftar = [
      Produk(
        id: 1,
        nama: 'Keripik Pisang',
        barcode: '8992761122331',
        kategori: 'snack',
        kategoriLabel: 'Makanan Ringan',
        harga: 15000,
        deskripsi: '',
        gambar: null,
        stok: 10,
      ),
      Produk(
        id: 2,
        nama: 'Es Teh Manis',
        barcode: '060410066300',
        kategori: 'drink',
        kategoriLabel: 'Minuman',
        harga: 5000,
        deskripsi: '',
        gambar: null,
        stok: 8,
      ),
    ];

    expect(cariProdukDariScan(daftar, '2')?.nama, 'Es Teh Manis');
    expect(cariProdukDariScan(daftar, '8992761122331')?.nama, 'Keripik Pisang');
    // EAN-13 dengan leading zero harus tetap cocok dengan UPC-A 12 digit
    expect(cariProdukDariScan(daftar, '0060410066300')?.nama, 'Es Teh Manis');
    expect(
      cariProdukDariScan(daftar, 'https://toko.test/detail/1')?.id,
      1,
    );
    expect(cariProdukDariScan(daftar, 'keripik pisang')?.id, 1);
    expect(cariProdukDariScan(daftar, 'teh')?.id, 2);
    expect(cariProdukDariScan(daftar, 'tidak ada'), isNull);
  });

  test('AppUser membaca dan memperbarui data profil dengan aman', () {
    final user = AppUser.fromJson({
      'id': 7,
      'name': 'Budi',
      'email': 'budi@example.com',
      'no_hp': '081234567890',
      'is_admin': false,
      'foto_profil': 'https://snakcinaja.my.id/storage/foto/budi.jpg',
    });

    expect(user.nama, 'Budi');
    expect(user.fotoUrl, 'https://snakcinaja.my.id/storage/foto/budi.jpg');

    final diperbarui = user.copyWith(nama: 'Budi Santoso', noHp: '081299998888');
    expect(diperbarui.nama, 'Budi Santoso');
    expect(diperbarui.noHp, '081299998888');
    expect(diperbarui.email, 'budi@example.com');
    expect(diperbarui.toJson()['name'], 'Budi Santoso');
  });

  testWidgets('ProfilScreen menampilkan foto profil dan form edit profil', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'default_base_url': 'https://snakcinaja.my.id'});
    final app = await AppState.buat(autoRetryProduk: false);
    addTearDown(app.dispose);
    app.user = const AppUser(
      id: 1,
      nama: 'Budi',
      email: 'budi@example.com',
      noHp: '081234567890',
      isAdmin: false,
    );

    await tester.pumpWidget(
      AppScope(
        state: app,
        child: const MaterialApp(home: ProfilScreen()),
      ),
    );

    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Ubah foto profil'), findsOneWidget);
    expect(find.text('Data Akun'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
    expect(find.text('Budi'), findsWidgets);
  });

  test('muatProduk mengosongkan produk dan tetap loading tanpa error saat terdiskoneksi', () async {
    SharedPreferences.setMockInitialValues({
      'default_base_url': 'https://snakcinaja.my.id',
      'base_url': 'http://127.0.0.1:59999',
    });
    final app = await AppState.buat(autoRetryProduk: false);
    addTearDown(app.dispose);
    app.produk = [
      const Produk(
        id: 1,
        nama: 'Keripik Pisang',
        kategori: 'snack',
        kategoriLabel: 'Makanan Ringan',
        harga: 15000,
        deskripsi: '',
        gambar: null,
        stok: 5,
      ),
    ];

    await app.muatProduk(autoRetry: false);

    expect(app.produk, isEmpty);
    expect(app.errorProduk, isNull);
    expect(app.terputusServer, isTrue);
    expect(app.memuatProduk, isTrue);
  });
}
