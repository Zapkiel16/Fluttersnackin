# Panduan: Menghubungkan Flutter ke Laravel lewat API

## 1. Cara kerjanya

```
Flutter (HP)  --HTTP + JSON-->  routes/api.php  -->  Controller  -->  Database (SAMA dengan web)
```

- Web dan aplikasi memakai **database yang sama**: produk, akun, stok, dan transaksi.
  Produk yang ditambah admin di web langsung muncul di aplikasi, dan pesanan dari aplikasi muncul di web.
- Login aplikasi memakai **token**: setelah `POST /api/masuk` server membalas token, lalu aplikasi
  mengirimnya di setiap permintaan lewat header `Authorization: Bearer <token>`.
  (Di database hanya hash token yang disimpan, tabel `api_tokens`.)
- **Keranjang disimpan di HP** (web menyimpannya di session). Saat checkout aplikasi hanya mengirim
  `produk_id + jumlah + catatan`; **harga, diskon, dan total dihitung ulang oleh server**.

## 2. Pasang di Laravel

Butuh PHP 8.4 atau lebih baru (sesuai `vendor` proyek ini).

1. Ekstrak `laravel_api_patch.zip` ke **folder utama proyek Laravel**, timpa jika diminta
   (hanya 4 file lama yang berubah, semuanya hanya penambahan: `bootstrap/app.php`,
   `app/Models/User.php`, `app/Models/Transaksi.php`, `app/Services/Promo.php`).
2. Jalankan:
   ```
   php artisan migrate
   php artisan db:seed --class=ProdukSeeder      # 10 produk contoh (boleh diulang, tidak dobel)
   php artisan storage:link                      # supaya gambar produk bisa dibuka
   ```
   Kalau muncul "link already exists" padahal `public/storage` adalah folder biasa (bukan shortcut),
   hapus folder `public/storage` lalu jalankan `php artisan storage:link` lagi.
3. (Opsional) simpan gambar QRIS di `public/images/qris.png`. Aplikasi menampilkannya di halaman pembayaran.
4. Jalankan server agar bisa diakses HP:
   ```
   php artisan serve --host=0.0.0.0 --port=8000
   ```
5. Cari IP laptop (`ipconfig` di Windows, `ifconfig` di Mac/Linux), misalnya `192.168.1.10`, lalu buka
   `http://192.168.1.10:8000/api/ping` di browser HP. Harus muncul `"sukses":true`.
   Kalau tidak bisa dibuka: HP dan laptop harus satu WiFi, dan izinkan port 8000 di firewall laptop.

Akun admin bawaan (dari `AdminSeeder`): `admin@snackinaja.test` / `1234567890`.

## 3. Jalankan Flutter

1. Ekstrak `snackinaja_flutter.zip`, lalu di foldernya:
   ```
   flutter pub get
   flutter run
   ```
2. Di halaman **Masuk**, tekan ikon gerigi (kanan atas) dan isi alamat server:
   - Bawaan: `http://127.0.0.1:8000`
   - Emulator Android / HP via USB: jalankan dulu `adb reverse tcp:8000 tcp:8000`
   - HP lewat WiFi (tanpa kabel): `http://IP-LAPTOP:8000`
   Tekan **Tes koneksi** sampai muncul "Terhubung ke server".

## 4. Daftar endpoint

Semua alamat berawalan `/api`. Balasan selalu berbentuk
`{ "sukses": true, "pesan": "...", "data": {...} }` atau `{ "sukses": false, "pesan": "...", "errors": {...} }`.

| Method | Alamat | Login | Fungsi |
|---|---|---|---|
| GET | `/ping` | - | cek koneksi |
| POST | `/masuk` | - | login pakai email atau no. HP, balasan: token + user |
| POST | `/daftar` | - | buat akun, balasan: token + user |
| POST | `/lupa-password` | - | kirim link reset ke email |
| POST | `/keluar` | wajib | hapus token yang sedang dipakai |
| GET | `/saya` | wajib | data akun |
| PUT | `/profil` | wajib | ubah nama, email, no. HP |
| GET | `/produk` | - | daftar produk (`?q=` cari, `?kategori=snack|drink`) |
| GET | `/produk/{id}` | - | detail produk |
| POST | `/promo/cek` | - | cek kode promo |
| POST | `/checkout` | opsional | buat pesanan (tanpa token = tamu, kirim `pemesan`) |
| GET | `/transaksi/{id}` | opsional | detail pesanan (pemilik, atau tamu dengan `?kode=`) |
| GET | `/pesanan` | wajib | riwayat pesanan akun |
| POST | `/pesanan/tamu` | - | riwayat pesanan tamu dari HP ini |
| GET/POST | `/admin/produk` | admin | daftar + ringkasan / tambah produk (multipart bila ada gambar) |
| POST/PUT | `/admin/produk/{id}` | admin | ubah produk |
| PATCH | `/admin/produk/{id}/stok` | admin | ubah stok saja |
| DELETE | `/admin/produk/{id}` | admin | hapus produk |

Contoh dari terminal:

```
curl -X POST http://IP:8000/api/masuk -H "Accept: application/json" \
     -H "Content-Type: application/json" \
     -d '{"akun":"admin@snackinaja.test","password":"1234567890"}'
```

## 5. Membuat endpoint baru (pola yang dipakai)

1. **Route** di `routes/api.php`, contoh: `Route::get('/produk/{id}', [ProdukApiController::class, 'show']);`
2. **Controller** di `app/Http/Controllers/Api/`: validasi (`$request->validate`), ambil data, balas dengan `Respon::ok(...)`.
3. **Resource** (`app/Http/Resources/`) menentukan bentuk JSON sebuah model, sehingga tidak membocorkan kolom yang tidak perlu.
4. Pasang middleware di route: `auth.api` (wajib login), `auth.api:opsional` (akun atau tamu), `admin.api` (khusus admin).
5. Di Flutter: tambah method di `lib/services/api_client.dart`, panggil dari `lib/state/app_state.dart`, tampilkan di layar.

## 6. Catatan

- Token tidak punya masa berlaku; ia berhenti berlaku saat pengguna keluar. Untuk produksi, tambahkan kolom `expires_at`
  atau pindah ke Laravel Sanctum (`php artisan install:api`), polanya sama.
- Pesanan tamu diberi `kode_akses` rahasia yang disimpan di HP. Kalau tamu lalu masuk/daftar, pesanannya otomatis dipindah ke akunnya
  (mirip `klaimPesananTamu` di web).
- Untuk rilis, ganti `http://` menjadi `https://` dan hapus `usesCleartextTraffic` di `AndroidManifest.xml`.
