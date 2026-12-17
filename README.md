# SnackinAja Flutter — MFR Prototype

## Akun demo
- Admin: `admin@snackinaja.test` / `admin123`
- User: `user@snackinaja.test` / `user123`
- Kredensial lain ditolak.

## MFR yang diimplementasikan dalam prototipe lokal
- Login valid/tidak valid.
- Daftar produk, harga, stok, detail produk.
- Memilih jumlah; jumlah di atas stok ditolak.
- Memilih beberapa produk dan kalkulasi total pembayaran.
- Simulasi pembayaran berhasil/gagal dan status transaksi.
- Transaksi difilter berdasarkan email akun yang sedang login.
- Profil pengguna.
- Menu pembaruan stok hanya muncul untuk admin demo.
- Logout mengembalikan pengguna ke halaman login.

## Batasan
Prototipe ini memakai data contoh dalam memori; data akan reset saat aplikasi ditutup. Login demo ditanam di source code. Pembayaran hanya simulasi, belum menggunakan payment gateway. Belum terhubung ke backend Laravel/API atau database. Untuk produksi, autentikasi, role admin, transaksi, dan stok harus diverifikasi di server.
