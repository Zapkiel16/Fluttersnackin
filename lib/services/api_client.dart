
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

/// Error dari server / jaringan.
class ApiException implements Exception {
  ApiException(
    this.pesan, {
    this.status = 0,
    this.errors = const {},
  });

  final String pesan;
  final int status;
  final Map<String, String> errors;

  bool get tidakLogin => status == 401;

  @override
  String toString() => pesan;
}

/// Semua komunikasi ke API Laravel.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    this.token,
  });

  String baseUrl;
  String? token;

  static const _timeout = Duration(seconds: 20);

  // --------------------------------------------------
  // URL DAN HEADER
  // --------------------------------------------------

  Uri _uri(
    String path, [
    Map<String, String>? query,
  ]) {
    final dasar = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');

    return Uri.parse('$dasar/api$path').replace(
      queryParameters: query,
    );
  }

  Map<String, String> get _header => {
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

  // --------------------------------------------------
  // REQUEST JSON
  // --------------------------------------------------

  Future<Map<String, dynamic>> _kirim(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    try {
      final req = http.Request(method, _uri(path, query));

      req.headers.addAll(_header);

      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }

      final stream = await req.send().timeout(_timeout);
      final res = await http.Response.fromStream(stream);

      return _baca(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Server tidak merespons. Periksa koneksi dan alamat server.',
      );
    } catch (e) {
      throw ApiException(
        'Tidak bisa terhubung ke server ($baseUrl). '
        'Periksa koneksi internet dan alamat server.',
      );
    }
  }

  // --------------------------------------------------
  // REQUEST MULTIPART / UPLOAD GAMBAR
  // --------------------------------------------------

  Future<Map<String, dynamic>> _kirimMultipart(
    String path,
    Map<String, String> fields,
    String? pathGambar,
  ) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        _uri(path),
      );

      req.headers.addAll(_header);
      req.fields.addAll(fields);

      if (pathGambar != null && pathGambar.isNotEmpty) {
        req.files.add(
          await http.MultipartFile.fromPath(
            'gambar',
            pathGambar,
          ),
        );
      }

      final stream = await req.send().timeout(
        const Duration(seconds: 60),
      );

      final res = await http.Response.fromStream(stream);

      return _baca(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'Unggah terlalu lama. Coba gunakan gambar yang lebih kecil.',
      );
    } catch (e) {
      throw ApiException(
        'Tidak bisa mengunggah gambar ke server ($baseUrl).',
      );
    }
  }

  // --------------------------------------------------
  // MEMBACA RESPONSE SERVER
  // --------------------------------------------------

  Map<String, dynamic> _baca(http.Response res) {
    Map<String, dynamic> json;

    try {
      json = Map<String, dynamic>.from(
        jsonDecode(
          utf8.decode(res.bodyBytes),
        ) as Map,
      );
    } catch (_) {
      throw ApiException(
        'Balasan server tidak dikenali '
        '(kode ${res.statusCode}).',
        status: res.statusCode,
      );
    }

    if (res.statusCode >= 400 ||
        json['success'] == false ||
        json['sukses'] == false) {
      final errors = <String, String>{};

      final raw = json['errors'];

      if (raw is Map) {
        raw.forEach((k, v) {
          if (v is List && v.isNotEmpty) {
            errors['$k'] = '${v.first}';
          }
        });
      }

      throw ApiException(
        '${json['message'] ?? json['pesan'] ?? 'Terjadi kesalahan (${res.statusCode}).'}',
        status: res.statusCode,
        errors: errors,
      );
    }

    return json;
  }

  Map<String, dynamic> _data(
    Map<String, dynamic> json,
  ) {
    final raw = json['data'];

    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }

    return {};
  }

  int _int(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }

  // --------------------------------------------------
  // NORMALISASI URL GAMBAR
  // --------------------------------------------------

  Map<String, dynamic> _normalisasiGambar(
    Map<String, dynamic> data, {
    String kunci = 'gambar',
  }) {
    final gambar = data[kunci];

    if (gambar is String && gambar.trim().isNotEmpty) {
      final nilai = gambar.trim();
      final uriGambar = Uri.tryParse(nilai);
      final uriServer = Uri.tryParse(baseUrl);

      if (uriGambar != null && uriServer != null) {
        if (!uriGambar.hasScheme) {
          final dasar = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
          final path = nilai.replaceFirst(RegExp(r'^/+'), '');
          if (path.startsWith('storage/') || path.startsWith('images/')) {
            data[kunci] = '$dasar/$path';
          } else {
            data[kunci] = '$dasar/storage/$path';
          }
        } else if (uriGambar.host == 'localhost' ||
            uriGambar.host == '127.0.0.1') {
          data[kunci] = uriGambar.replace(
            scheme: uriServer.scheme,
            host: uriServer.host,
            port: uriServer.hasPort ? uriServer.port : null,
          ).toString();
        }
      }
    }

    return data;
  }

  AppUser _parseUser(Map<String, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    for (final kunci in const [
      'foto_profil',
      'foto_url',
      'avatar_url',
      'foto',
      'avatar',
      'photo',
      'gambar',
      'image',
    ]) {
      _normalisasiGambar(data, kunci: kunci);
    }
    return AppUser.fromJson(data);
  }

  // --------------------------------------------------
  // PARSING DAFTAR PRODUK
  // --------------------------------------------------

  List<Produk> _daftarProduk(dynamic raw) {
    if (raw is! List) return [];

    return raw.map((e) {
      final data = Map<String, dynamic>.from(e as Map);

      return Produk.fromJson(
        _normalisasiGambar(data),
      );
    }).toList();
  }

  // --------------------------------------------------
  // UMUM
  // --------------------------------------------------

  Future<void> ping() async {
    await _kirim('GET', '/produk');
  }

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  Future<(String, AppUser)> masuk(
    String akun,
    String password, {
    List<Map<String, dynamic>> pesananTamu = const [],
  }) async {
    final json = await _kirim(
      'POST',
      '/login',
      body: {
        'email': akun,
        'password': password,
      },
    );

    final user = _parseUser(
      Map<String, dynamic>.from(json['user'] as Map),
    );

    return ('${json['token']}', user);
  }

  // --------------------------------------------------
  // REGISTER
  // --------------------------------------------------

  Future<(String, AppUser)> daftar({
    required String nama,
    required String email,
    required String noHp,
    required String password,
    required String konfirmasi,
    List<Map<String, dynamic>> pesananTamu = const [],
  }) async {
    final json = await _kirim(
      'POST',
      '/register',
      body: {
        'name': nama,
        'email': email,
        'no_hp': noHp,
        'password': password,
        'password_confirmation': konfirmasi,
      },
    );

    final user = _parseUser(
      Map<String, dynamic>.from(json['user'] as Map),
    );

    return ('${json['token']}', user);
  }

  // --------------------------------------------------
  // LUPA PASSWORD
  // --------------------------------------------------

  Future<String> lupaPassword(String email) async {
    final json = await _kirim(
      'POST',
      '/lupa-password',
      body: {'email': email},
    );

    return '${json['message'] ?? json['pesan'] ?? ''}';
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> keluar() async {
    await _kirim('POST', '/logout');
  }

  // --------------------------------------------------
  // DATA USER
  // --------------------------------------------------

  Future<AppUser> saya() async {
    final json = await _kirim('GET', '/user');
    final rawUser = json['user'] ?? json['data'] ?? json;

    return _parseUser(
      Map<String, dynamic>.from(rawUser as Map),
    );
  }

  // --------------------------------------------------
  // UBAH PROFIL
  // --------------------------------------------------

  Future<AppUser> ubahProfil({
    required String nama,
    required String email,
    required String noHp,
  }) async {
    final json = await _kirim(
      'PUT',
      '/profil',
      body: {
        'name': nama,
        'email': email,
        'no_hp': noHp,
      },
    );

    final data = _data(json);

    return _parseUser(
      Map<String, dynamic>.from(
        (data['user'] ?? json['user']) as Map,
      ),
    );
  }

  // --------------------------------------------------
  // PRODUK PUBLIK
  // --------------------------------------------------

  Future<List<Produk>> produk() async {
    final json = await _kirim('GET', '/produk');

    return _daftarProduk(json['data']);
  }

  Future<Produk> produkDetail(int id) async {
    final json = await _kirim(
      'GET',
      '/produk/$id',
    );

    return Produk.fromJson(
      _normalisasiGambar(
        Map<String, dynamic>.from(json['data'] as Map),
      ),
    );
  }

  // --------------------------------------------------
  // PROMO
  // --------------------------------------------------

  Future<Promo> cekPromo(
    String kode,
    int subtotal,
  ) async {
    final json = await _kirim(
      'POST',
      '/promo/cek',
      body: {
        'kode': kode,
        'subtotal': subtotal,
      },
    );

    return Promo.fromJson(_data(json));
  }

  // --------------------------------------------------
  // CHECKOUT
  // --------------------------------------------------

  Future<Transaksi> checkout({
    required String metode,
    required List<ItemKeranjang> items,
    String? kodePromo,
    Tamu? tamu,
  }) async {
    final json = await _kirim(
      'POST',
      '/checkout',
      body: {
        'metode': metode,
        if (kodePromo != null)
          'kode_promo': kodePromo,
        'items': [
          for (final item in items)
            {
              'produk_id': item.produk.id,
              'jumlah': item.jumlah,
              'catatan': item.catatan,
            },
        ],
        if (tamu != null)
          'pemesan': tamu.toJson(),
      },
    );

    final data = _data(json);

    return Transaksi.fromJson(
      Map<String, dynamic>.from(
        data['transaksi'] as Map,
      ),
    );
  }

  // --------------------------------------------------
  // PESANAN USER
  // --------------------------------------------------

  Future<List<Transaksi>> pesananSaya() async {
    final json = await _kirim('GET', '/pesanan');

    final data = _data(json);

    return _daftarTransaksi(data['pesanan']);
  }

  Future<List<Transaksi>> pesananTamu(
    List<Map<String, dynamic>> pesanan,
  ) async {
    final json = await _kirim(
      'POST',
      '/pesanan/tamu',
      body: {'pesanan': pesanan},
    );

    final data = _data(json);

    return _daftarTransaksi(data['pesanan']);
  }

  List<Transaksi> _daftarTransaksi(dynamic raw) {
    if (raw is! List) return [];

    return raw.map((e) {
      return Transaksi.fromJson(
        Map<String, dynamic>.from(e as Map),
      );
    }).toList();
  }

  // --------------------------------------------------
  // ADMIN: DAFTAR PRODUK
  // --------------------------------------------------

  Future<(RingkasanAdmin, List<Produk>)> adminProduk() async {
    final json = await _kirim(
      'GET',
      '/admin/produk',
    );

    // Struktur Laravel:
    // {
    //   "success": true,
    //   "total": 8,
    //   "data": [...]
    // }

    final total = _int(json['total']);

    final daftar = _daftarProduk(json['data']);

    final ringkasan = RingkasanAdmin(
      jumlahProduk: total,
      totalStok: daftar.fold<int>(
        0,
        (jumlah, produk) => jumlah + produk.stok,
      ),
      jumlahMenipis: daftar.where(
        (produk) =>
            produk.stok > 0 && produk.stok <= 10,
      ).length,
      jumlahHabis: daftar.where(
        (produk) => produk.stok == 0,
      ).length,
    );

    return (ringkasan, daftar);
  }

  // --------------------------------------------------
  // ADMIN: TAMBAH / EDIT PRODUK
  // --------------------------------------------------

  Future<void> adminSimpanProduk({
    int? id,
    required String nama,
    required String kategori,
    required int harga,
    required int stok,
    required String deskripsi,
    String? pathGambar,
  }) async {
    await _kirimMultipart(
      id == null
          ? '/admin/produk'
          : '/admin/produk/$id',
      {
        if (id != null) '_method': 'PUT',
        'nama': nama,
        'kategori': kategori,
        'harga': '$harga',
        'stok': '$stok',
        'deskripsi': deskripsi,
      },
      pathGambar,
    );
  }

  // --------------------------------------------------
  // ADMIN: UBAH STOK
  // --------------------------------------------------

  Future<void> adminUbahStok(
    int id,
    int stok,
  ) async {
    await _kirim(
      'PATCH',
      '/admin/produk/$id/stok',
      body: {'stok': stok},
    );
  }

  // --------------------------------------------------
  // ADMIN: HAPUS PRODUK
  // --------------------------------------------------

  Future<void> adminHapus(int id) async {
    await _kirim(
      'DELETE',
      '/admin/produk/$id',
    );
  }
}
