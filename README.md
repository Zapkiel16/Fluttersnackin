# SnackinAja (Flutter)

Aplikasi mobile yang terhubung ke Laravel lewat API. Panduan lengkap ada di `PANDUAN_API.md`.

```
flutter pub get
flutter run
```

Di halaman Masuk, tekan ikon gerigi untuk mengisi alamat server Laravel
(bawaan: `http://127.0.0.1:8000`).

Agar `127.0.0.1:8000` jalan di Emulator Android / HP via USB, jalankan sekali:

```
adb reverse tcp:8000 tcp:8000
```

(Di Web, Desktop, dan iOS Simulator tidak perlu apa-apa.)

Struktur: `lib/services/api_client.dart` (semua panggilan API), `lib/state/app_state.dart`
(sesi, keranjang, promo, checkout), `lib/screens/` (satu file per halaman).
