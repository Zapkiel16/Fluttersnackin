import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../models/models.dart';
import '../services/api_client.dart';

/// Pusat data aplikasi: sesi login, produk, keranjang, dan promo.
class AppState extends ChangeNotifier {
  AppState._(this._prefs, this.api);

  final SharedPreferences _prefs;
  final ApiClient api;

  static const int jumlahMaks = 99;

  AppUser? user;
  Uint8List? fotoProfilBytes;
  Tamu? tamu;
  bool siap = false;
  String? pesanMulai; // info kalau sesi gagal dipulihkan (mis. server mati)

  List<Produk> produk = [];
  bool memuatProduk = false;
  bool terputusServer = false;
  String? errorProduk;
  Timer? _retryProdukTimer;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _retryProdukTimer?.cancel();
    super.dispose();
  }

  final List<ItemKeranjang> keranjang = [];
  Promo? promo;

  List<Map<String, dynamic>> _pesananTamu =
      []; // [{id, kode}] pesanan tamu di HP ini

  static Future<AppState> buat({bool autoRetryProduk = true}) async {
    final prefs = await SharedPreferences.getInstance();
    // Jika defaultBaseUrl berubah (mis. dari IP lokal ke hosting), bersihkan base_url lama.
    if (prefs.getString('default_base_url') != defaultBaseUrl) {
      await prefs.remove('base_url');
      await prefs.setString('default_base_url', defaultBaseUrl);
    }
    final api = ApiClient(
      baseUrl: _rapikanBaseUrl(prefs.getString('base_url') ?? defaultBaseUrl),
      token: prefs.getString('token'),
    );
    final state = AppState._(prefs, api);
    await state._pulihkan(autoRetryProduk: autoRetryProduk);
    return state;
  }

  static String _rapikanBaseUrl(String url) {
    var bersih = url.trim();
    if (bersih.isEmpty) return defaultBaseUrl;
    if (!bersih.startsWith('http://') && !bersih.startsWith('https://')) {
      final hostLokal = bersih.startsWith('localhost') ||
          bersih.startsWith('127.') ||
          bersih.startsWith('10.') ||
          bersih.startsWith('192.168.');
      bersih = hostLokal ? 'http://$bersih' : 'https://$bersih';
    }
    while (bersih.endsWith('/')) {
      bersih = bersih.substring(0, bersih.length - 1);
    }
    return bersih;
  }

  // ---------------- Sesi ----------------
  bool get sudahMasukAkun => user != null;
  bool get adaPemesan => user != null || tamu != null;
  bool get isAdmin => user?.isAdmin ?? false;
  String get namaPemesan => user?.nama ?? tamu?.nama ?? '';
  String get baseUrl => api.baseUrl;

  Future<void> _pulihkan({bool autoRetryProduk = true}) async {
    final tamuJson = _prefs.getString('tamu');
    if (tamuJson != null) {
      tamu = Tamu.fromJson(
        Map<String, dynamic>.from(jsonDecode(tamuJson) as Map),
      );
    }
    final keranjangJson = _prefs.getString('keranjang');
    if (keranjangJson != null) {
      try {
        for (final e in jsonDecode(keranjangJson) as List) {
          keranjang.add(
            ItemKeranjang.fromJson(Map<String, dynamic>.from(e as Map)),
          );
        }
      } catch (_) {
        keranjang.clear();
      }
    }
    final tamuPesananJson = _prefs.getString('pesanan_tamu');
    if (tamuPesananJson != null) {
      _pesananTamu = (jsonDecode(tamuPesananJson) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    if (api.token != null) {
      await pulihkanSesi();
    }
    siap = true;
    notifyListeners();
    muatProduk(autoRetry: autoRetryProduk);
  }

  Future<void> pulihkanSesi() async {
    if (api.token == null) return;
    try {
      user = await api.saya();
      terputusServer = false;
      _muatProfilLokal();
    } on ApiException catch (e) {
      if (e.tidakLogin) {
        await _hapusToken();
      } else {
        terputusServer = true;
      }
    } catch (_) {
      terputusServer = true;
    }
  }

  Future<void> _hapusToken() async {
    api.token = null;
    await _prefs.remove('token');
  }

  Future<void> ubahBaseUrl(String url) async {
    final bersih = _rapikanBaseUrl(url);
    api.baseUrl = bersih;
    await _prefs.setString('base_url', bersih);
    notifyListeners();
  }

  Future<void> _mulaiSesi(String token, AppUser u) async {
    api.token = token;
    user = u;
    tamu = null;
    _pesananTamu = [];
    pesanMulai = null;
    await _prefs.setString('token', token);
    await _prefs.remove('tamu');
    await _prefs.remove('pesanan_tamu');
    _muatProfilLokal();
    notifyListeners();
  }

  void _muatProfilLokal() {
    final u = user;
    if (u == null) {
      fotoProfilBytes = null;
      return;
    }

    final lokalJson = _prefs.getString('profil_lokal_${u.id}');
    if (lokalJson != null) {
      try {
        final data = Map<String, dynamic>.from(jsonDecode(lokalJson) as Map);
        user = u.copyWith(
          nama: data['name'] as String?,
          email: data['email'] as String?,
          noHp: data['no_hp'] as String?,
        );
      } catch (_) {
        // Abaikan jika JSON lokal rusak
      }
    }

    final fotoBase64 = _prefs.getString('foto_profil_${u.id}');
    if (fotoBase64 != null && fotoBase64.isNotEmpty) {
      try {
        fotoProfilBytes = base64Decode(fotoBase64);
      } catch (_) {
        fotoProfilBytes = null;
      }
    } else {
      fotoProfilBytes = null;
    }
  }

  Future<void> masuk(String akun, String password) async {
    final (token, u) = await api.masuk(
      akun,
      password,
      pesananTamu: _pesananTamu,
    );
    await _mulaiSesi(token, u);
  }

  Future<void> daftar({
    required String nama,
    required String email,
    required String noHp,
    required String password,
    required String konfirmasi,
  }) async {
    final (token, u) = await api.daftar(
      nama: nama,
      email: email,
      noHp: noHp,
      password: password,
      konfirmasi: konfirmasi,
      pesananTamu: _pesananTamu,
    );
    await _mulaiSesi(token, u);
  }

  Future<void> masukSebagaiTamu(Tamu t) async {
    tamu = t;
    await _prefs.setString('tamu', jsonEncode(t.toJson()));
    notifyListeners();
  }

  Future<void> keluar() async {
    if (api.token != null) {
      try {
        await api.keluar();
      } catch (_) {
        // tetap keluar di HP walaupun server tidak terjangkau
      }
    }
    await _hapusToken();
    user = null;
    fotoProfilBytes = null;
    tamu = null;
    _pesananTamu = [];
    keranjang.clear();
    promo = null;
    await _prefs.remove('tamu');
    await _prefs.remove('keranjang');
    await _prefs.remove('pesanan_tamu');
    notifyListeners();
  }

  /// Dipanggil kalau server membalas 401 (token kadaluarsa / dicabut).
  Future<void> sesiBerakhir() async {
    await _hapusToken();
    user = null;
    fotoProfilBytes = null;
    notifyListeners();
  }

  Future<void> simpanFotoProfil(Uint8List bytes) async {
    final u = user;
    if (u == null) return;
    fotoProfilBytes = bytes;
    await _prefs.setString('foto_profil_${u.id}', base64Encode(bytes));
    notifyListeners();
  }

  Future<void> hapusFotoProfil() async {
    final u = user;
    if (u == null) return;
    fotoProfilBytes = null;
    await _prefs.remove('foto_profil_${u.id}');
    notifyListeners();
  }

  Future<String> perbaruiProfil({
    required String nama,
    required String email,
    required String noHp,
  }) async {
    final u = user;
    try {
      user = await api.ubahProfil(nama: nama, email: email, noHp: noHp);
      if (u != null) {
        await _prefs.remove('profil_lokal_${u.id}');
      }
      notifyListeners();
      return 'Profil berhasil diperbarui!';
    } on ApiException catch (e) {
      if (u != null && (e.status == 404 || e.status == 405)) {
        user = u.copyWith(nama: nama, email: email, noHp: noHp);
        await _prefs.setString(
          'profil_lokal_${u.id}',
          jsonEncode({'name': nama, 'email': email, 'no_hp': noHp}),
        );
        notifyListeners();
        return 'Profil disimpan di perangkat (endpoint ubah profil belum aktif di server).';
      }
      rethrow;
    }
  }

  // ---------------- Produk ----------------
  Future<void> muatProduk({bool autoRetry = true}) async {
    if (_disposed) return;
    _retryProdukTimer?.cancel();
    memuatProduk = true;
    errorProduk = null;
    notifyListeners();
    try {
      final hasil = await api.produk();
      if (_disposed) return;
      produk = hasil;
      terputusServer = false;
      memuatProduk = false;
    } catch (_) {
      if (_disposed) return;
      // Saat terdiskoneksi: kosongkan daftar produk & pertahankan loading tanpa error.
      produk = [];
      errorProduk = null;
      terputusServer = true;
      memuatProduk = true;
      if (autoRetry) {
        _retryProdukTimer = Timer(
          const Duration(seconds: 4),
          () => muatProduk(autoRetry: true),
        );
      }
    }
    if (!_disposed) notifyListeners();
  }

  // ---------------- Keranjang ----------------
  int get jumlahDiKeranjang => keranjang.length;
  List<ItemKeranjang> get terpilih =>
      keranjang.where((i) => i.dipilih).toList();
  int get totalBarang => terpilih.fold(0, (s, i) => s + i.jumlah);
  int get totalHarga => terpilih.fold(0, (s, i) => s + i.subtotal);
  int get totalDiskon => promo == null ? 0 : promo!.diskon(totalHarga);
  int get totalTagihan => totalHarga - totalDiskon;
  bool get semuaDipilih =>
      keranjang.isNotEmpty && keranjang.every((i) => i.dipilih);

  void tambahKeKeranjang(Produk p, int jumlah) {
    final ada = keranjang.where((i) => i.produk.id == p.id);
    if (ada.isNotEmpty) {
      final item = ada.first;
      item.produk = p;
      item.jumlah = (item.jumlah + jumlah).clamp(1, jumlahMaks);
    } else {
      keranjang.add(
        ItemKeranjang(produk: p, jumlah: jumlah.clamp(1, jumlahMaks)),
      );
    }
    _simpanKeranjang();
    notifyListeners();
  }

  void ubahJumlah(int produkId, int selisih) {
    final item = keranjang.firstWhere((i) => i.produk.id == produkId);
    item.jumlah = (item.jumlah + selisih).clamp(1, jumlahMaks);
    _simpanKeranjang();
    notifyListeners();
  }

  void hapusItem(int produkId) {
    keranjang.removeWhere((i) => i.produk.id == produkId);
    _simpanKeranjang();
    notifyListeners();
  }

  void pilihItem(int produkId, bool nilai) {
    keranjang.firstWhere((i) => i.produk.id == produkId).dipilih = nilai;
    _simpanKeranjang();
    notifyListeners();
  }

  void pilihSemua(bool nilai) {
    for (final i in keranjang) {
      i.dipilih = nilai;
    }
    _simpanKeranjang();
    notifyListeners();
  }

  /// Catatan diketik langsung, jadi tidak perlu membangun ulang layar tiap huruf.
  void setCatatan(int produkId, String catatan) {
    keranjang.firstWhere((i) => i.produk.id == produkId).catatan = catatan
        .trim();
    _simpanKeranjang();
  }

  void _simpanKeranjang() {
    _prefs.setString(
      'keranjang',
      jsonEncode(keranjang.map((i) => i.toJson()).toList()),
    );
  }

  // ---------------- Promo ----------------
  Future<String> terapkanPromo(String kode) async {
    promo = await api.cekPromo(kode, totalHarga);
    notifyListeners();
    return 'Kode promo "${promo!.kode}" berhasil dipakai.';
  }

  void hapusPromo() {
    promo = null;
    notifyListeners();
  }

  // ---------------- Checkout & pesanan ----------------
  Future<Transaksi> checkout(String metode) async {
    final dipilih = terpilih;
    final Transaksi t;
    try {
      t = await api.checkout(
        metode: metode,
        items: dipilih,
        kodePromo: promo?.kode,
        tamu: user == null ? tamu : null,
      );
    } on ApiException catch (e) {
      if (e.tidakLogin) await sesiBerakhir();
      rethrow;
    }

    keranjang.removeWhere((i) => i.dipilih);
    promo = null;
    _simpanKeranjang();

    if (user == null && t.kodeAkses != null) {
      _pesananTamu.add({'id': t.id, 'kode': t.kodeAkses});
      await _prefs.setString('pesanan_tamu', jsonEncode(_pesananTamu));
    }
    notifyListeners();
    muatProduk(); // stok sudah berubah
    return t;
  }

  Future<List<Transaksi>> muatPesanan() async {
    try {
      if (user != null) return await api.pesananSaya();
      return await api.pesananTamu(_pesananTamu);
    } on ApiException catch (e) {
      if (e.tidakLogin) await sesiBerakhir();
      rethrow;
    }
  }
}
