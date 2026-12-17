int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class Produk {
  const Produk({
    required this.id,
    required this.nama,
    this.barcode,
    required this.kategori,
    required this.kategoriLabel,
    required this.harga,
    required this.deskripsi,
    required this.gambar,
    required this.stok,
  });

  final int id;
  final String nama;
  final String? barcode;
  final String kategori; // snack | drink
  final String kategoriLabel;
  final int harga;
  final String deskripsi;
  final String? gambar;
  final int stok;

  factory Produk.fromJson(Map<String, dynamic> j) => Produk(
    id: _int(j['id']),
    nama: '${j['nama']}',
    barcode: j['barcode']?.toString(),
    kategori: '${j['kategori']}',
    kategoriLabel: '${j['kategori_label'] ??
        (j['kategori'] == 'drink' ? 'Minuman' : 'Makanan Ringan')}',
    harga: _int(j['harga']),
    deskripsi: '${j['deskripsi'] ?? ''}',
    gambar: j['gambar'] as String?,
    stok: _int(j['stok']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    if (barcode != null) 'barcode': barcode,
    'kategori': kategori,
    'kategori_label': kategoriLabel,
    'harga': harga,
    'deskripsi': deskripsi,
    'gambar': gambar,
    'stok': stok,
  };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.isAdmin,
    this.fotoUrl,
  });

  final int id;
  final String nama;
  final String email;
  final String noHp;
  final bool isAdmin;
  final String? fotoUrl;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: _int(j['id']),
    nama: '${j['name'] ?? j['nama'] ?? ''}',
    email: '${j['email'] ?? ''}',
    noHp: '${j['no_hp'] ?? ''}',
    isAdmin: j['is_admin'] == true,
    fotoUrl: (j['foto_profil'] ??
            j['foto_url'] ??
            j['avatar_url'] ??
            j['foto'] ??
            j['avatar'] ??
            j['photo'] ??
            j['gambar'] ??
            j['image'])
        ?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': nama,
    'email': email,
    'no_hp': noHp,
    'is_admin': isAdmin,
    if (fotoUrl != null) 'foto_profil': fotoUrl,
  };

  AppUser copyWith({
    String? nama,
    String? email,
    String? noHp,
    String? fotoUrl,
  }) => AppUser(
    id: id,
    nama: nama ?? this.nama,
    email: email ?? this.email,
    noHp: noHp ?? this.noHp,
    isAdmin: isAdmin,
    fotoUrl: fotoUrl ?? this.fotoUrl,
  );
}

/// Biodata tamu (guest), disimpan di HP.
class Tamu {
  const Tamu({required this.nama, required this.email, required this.noHp});

  final String nama;
  final String email;
  final String noHp;

  factory Tamu.fromJson(Map<String, dynamic> j) =>
      Tamu(nama: '${j['nama']}', email: '${j['email']}', noHp: '${j['no_hp']}');

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'email': email,
    'no_hp': noHp,
  };
}

/// Satu baris di keranjang (disimpan di HP; harga final tetap dihitung server).
class ItemKeranjang {
  ItemKeranjang({
    required this.produk,
    this.jumlah = 1,
    this.catatan = '',
    this.dipilih = true,
  });

  Produk produk;
  int jumlah;
  String catatan;
  bool dipilih;

  int get subtotal => produk.harga * jumlah;

  factory ItemKeranjang.fromJson(Map<String, dynamic> j) => ItemKeranjang(
    produk: Produk.fromJson(Map<String, dynamic>.from(j['produk'] as Map)),
    jumlah: _int(j['jumlah']),
    catatan: '${j['catatan'] ?? ''}',
    dipilih: j['dipilih'] != false,
  );

  Map<String, dynamic> toJson() => {
    'produk': produk.toJson(),
    'jumlah': jumlah,
    'catatan': catatan,
    'dipilih': dipilih,
  };
}

class Promo {
  const Promo({required this.kode, required this.tipe, required this.nilai});

  final String kode;
  final String tipe; // persen | nominal
  final int nilai;

  factory Promo.fromJson(Map<String, dynamic> j) => Promo(
    kode: '${j['kode']}',
    tipe: '${j['tipe']}',
    nilai: _int(j['nilai']),
  );

  /// Rumus sama dengan App\Services\Promo::hitung() di Laravel.
  int diskon(int totalHarga) {
    if (tipe == 'persen') return (totalHarga * nilai / 100).round();
    return nilai < totalHarga ? nilai : totalHarga;
  }
}

class ItemPesanan {
  const ItemPesanan({
    required this.nama,
    required this.harga,
    required this.jumlah,
    required this.catatan,
    required this.subtotal,
  });

  final String nama;
  final int harga;
  final int jumlah;
  final String catatan;
  final int subtotal;

  factory ItemPesanan.fromJson(Map<String, dynamic> j) => ItemPesanan(
    nama: '${j['nama']}',
    harga: _int(j['harga']),
    jumlah: _int(j['jumlah']),
    catatan: '${j['catatan'] ?? ''}',
    subtotal: _int(j['subtotal']),
  );
}

class Transaksi {
  const Transaksi({
    required this.id,
    required this.status,
    required this.labelStatus,
    required this.metode,
    required this.namaPemesan,
    required this.items,
    required this.totalBarang,
    required this.totalHarga,
    required this.totalDiskon,
    required this.totalTagihan,
    required this.dibuatLabel,
    required this.qrisUrl,
    required this.kodeAkses,
  });

  final int id;
  final String status; // menunggu | dibayar | dibatalkan
  final String labelStatus;
  final String metode; // QRIS | Cash
  final String? namaPemesan;
  final List<ItemPesanan> items;
  final int totalBarang;
  final int totalHarga;
  final int totalDiskon;
  final int totalTagihan;
  final String dibuatLabel;
  final String? qrisUrl;
  final String? kodeAkses; // hanya ada saat pesanan tamu baru dibuat

  factory Transaksi.fromJson(Map<String, dynamic> j) => Transaksi(
    id: _int(j['id']),
    status: '${j['status']}',
    labelStatus: '${j['label_status']}',
    metode: '${j['metode']}',
    namaPemesan: j['nama_pemesan'] as String?,
    items: ((j['items'] as List?) ?? const [])
        .map((e) => ItemPesanan.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    totalBarang: _int(j['total_barang']),
    totalHarga: _int(j['total_harga']),
    totalDiskon: _int(j['total_diskon']),
    totalTagihan: _int(j['total_tagihan']),
    dibuatLabel: '${j['dibuat_label'] ?? ''}',
    qrisUrl: j['qris_url'] as String?,
    kodeAkses: j['kode_akses'] as String?,
  );
}

class RingkasanAdmin {
  const RingkasanAdmin({
    this.jumlahProduk = 0,
    this.totalStok = 0,
    this.jumlahMenipis = 0,
    this.jumlahHabis = 0,
  });

  final int jumlahProduk;
  final int totalStok;
  final int jumlahMenipis;
  final int jumlahHabis;

  factory RingkasanAdmin.fromJson(Map<String, dynamic> j) => RingkasanAdmin(
    jumlahProduk: _int(j['jumlah_produk']),
    totalStok: _int(j['total_stok']),
    jumlahMenipis: _int(j['jumlah_menipis']),
    jumlahHabis: _int(j['jumlah_habis']),
  );
}
