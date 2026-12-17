# Catatan Integrasi API Laravel

File yang disesuaikan:
- `lib/core/config.dart`: alamat server default menjadi `http://127.0.0.1:8010`.
- `lib/services/api_client.dart`: login, register, logout, user, daftar produk, detail produk, tes koneksi disesuaikan dengan endpoint Laravel yang sudah diuji.
- `lib/models/models.dart`: membaca field `name` dari Laravel dan label kategori fallback.
- `lib/screens/masuk_screen.dart`: label login menjadi email, karena endpoint Laravel saat ini memvalidasi email.

Endpoint Laravel yang sudah didukung dan diuji:
- `POST /api/register`
- `POST /api/login`
- `POST /api/logout`
- `GET /api/user`
- `GET /api/produk`
- `GET /api/produk/{id}`

Base URL harus diisi tanpa akhiran `/api`:
- Flutter Web/Desktop di PC: `http://127.0.0.1:8010`
- Android Emulator: `http://10.0.2.2:8010`
- HP fisik: `http://IP-LAN-KOMPUTER:8010`

Catatan:
Project Flutter juga memiliki fitur profil, lupa password, promo, checkout, pesanan, dan admin stok.
Endpoint untuk fitur-fitur tersebut belum termasuk dalam daftar `routes/api.php` Laravel yang sebelumnya diperlihatkan. Fitur tersebut belum dapat dipastikan berfungsi sampai endpoint backend terkait tersedia dan diuji.
