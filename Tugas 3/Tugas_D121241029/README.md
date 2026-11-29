# udaradisana

Aplikasi mobile Android berbasis Flutter untuk memantau indeks kualitas udara (US AQI) terbaru dari stasiun pemantauan terdekat di kota yang dicari pengguna melalui API publik World Air Quality Index (WAQI).

## Fitur Utama

- **Pencarian Kota (`FR-01`)**: Input nama kota (Mendukung kota Indonesia maupun internasional yang tersedia di WAQI), tombol `Cari`, tombol hapus teks, validasi input kosong, serta encoding URL yang aman.
- **Dashboard Kualitas Udara (`FR-02`)**: Menampilkan nilai **US AQI (WAQI)**, kategori warna + label teks, gauge segmen 0–500, polutan dominan, nama stasiun pemantauan aktual, waktu pengukuran terakhir yang tersedia, panduan aktivitas umum, subindeks polutan (`PM2.5`, `PM10`, `O3`, `NO2`, `SO2`, `CO` sebagai *Subindeks AQI*), dan atribusi sumber data.
- **UI Asinkron (`FR-03`)**: Menggunakan `FutureBuilder<AirQualityData>` dengan 4 kondisi eksplisit: *Initial*, *Loading*, *Error*, dan *Success*. `Future` disimpan pada state dan dibuat hanya saat pencarian atau muat ulang disengaja.
- **Penyimpanan Lokal (`FR-04`)**: Menyimpan kota terakhir yang berhasil dicari (`last_searched_city`) dan preferensi tema (`theme_mode`) menggunakan `SharedPreferencesAsync`, lalu memuat ulang kota tersebut otomatis saat aplikasi dibuka kembali.
- **Panduan AQI & Pengaturan (`FR-06`, `FR-07`)**: Penjelasan 6 kategori US AQI, perbedaan indeks vs konsentrasi, pilihan tema (`Sistem`, `Terang`, `Gelap`), serta tombol `Hapus kota tersimpan` dengan dialog konfirmasi.

## Arsitektur & Pemetaan Kebutuhan Tugas

| Kode | Kebutuhan | Implementasi | Berkas Utama |
|---|---|---|---|
| **R01** | Konsumsi REST API | `GET https://api.waqi.info/feed/{city}/?token=...` via `package:http` dengan timeout 15 detik | `lib/core/config/api_config.dart`, `lib/data/services/air_quality_api_service.dart` |
| **R02** | Asynchronous UI | `FutureBuilder<AirQualityData>` pada state `HomeScreenState` dengan proteksi request generation ID | `lib/presentation/screens/home_screen.dart` |
| **R03** | Penyimpanan Lokal | `SharedPreferencesAsync` melalui `LocalStorageService` (API modern `shared_preferences` 2.5.x tanpa cache sinkron global; hanya menyimpan `last_searched_city` dan `theme_mode`) | `lib/data/services/local_storage_service.dart` |

## Konfigurasi Token & Menjalankan Aplikasi

Aplikasi membaca token WAQI dari `--dart-define=WAQI_TOKEN=...` (tidak ada token yang disimpan di repositori). Dapatkan token gratis di <https://aqicn.org/data-platform/token/>.

```bash
flutter pub get
flutter run --dart-define=WAQI_TOKEN=YOUR_TOKEN
```

Build APK rilis Android:

```bash
flutter build apk --release --dart-define=WAQI_TOKEN=YOUR_TOKEN
```

Lokasi APK hasil build: `build/app/outputs/flutter-apk/app-release.apk`.

## Pengujian & Analisis Statis

```bash
dart format lib test
flutter analyze
flutter test
```

Seluruh pengujian unit dan widget menggunakan `MockClient` (`package:http/testing.dart`) dan penyimpanan in-memory sehingga berjalan offline tanpa token API asli.

## Skenario Demo untuk Dosen

1. Buka aplikasi dengan kondisi awal bersih: tampil layar awal *"Bagaimana kualitas udara hari ini?"* dan chip contoh kota (`Jakarta`, `Surabaya`, `Bandung`).
2. Ketik **Jakarta** lalu tekan **Cari**: indikator loading *"Memuat kualitas udara…"* tampil melalui `FutureBuilder`, lalu data US AQI, kategori, gauge segmen, stasiun, subindeks, dan atribusi muncul.
3. Matikan koneksi internet (atau masukkan kota yang tidak ada di stasiun WAQI): aplikasi menampilkan pesan error yang mudah dibaca dan tombol **Coba lagi**, tanpa menghapus kota terakhir yang tersimpan.
4. Nyalakan kembali koneksi internet dan tekan **Coba lagi** (atau buka ulang aplikasi): aplikasi otomatis memulihkan kota tersimpan (`Jakarta`) dan mengambil data terbaru dari WAQI.
5. Buka tab **Panduan AQI** untuk melihat 6 skala US AQI dan tab **Pengaturan** untuk mengubah tema (`Sistem` / `Terang` / `Gelap`) atau menghapus kota tersimpan.
