# Catatan Hasil Pengujian FixCampus

## Phase A — Foundation (28 Nov 2026)

- **Lingkungan:** Windows, Flutter `3.47.2` (stable), Dart `3.13.2`, Git `2.55.0`.
- **Perangkat Android:** Belum ada emulator atau perangkat fisik Android yang terhubung saat verifikasi Phase A (`flutter devices` hanya menampilkan Windows, Chrome, Edge).

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (47 file terformat) | 2026-11-29 | Phase 6 |
| `flutter analyze` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 3 info `prefer_initializing_formals`) | 2026-11-29 | Phase 6 |
| `flutter test` | U01–U06, W01–W07, Dark Mode + persistensi tema, Edit Biodata, Foto Profil | `PASS` (13/13 tes lulus) | 2026-11-29 | Phase 6 |
| `firebase deploy --only firestore:rules --project fauziah-e8ce5` | Deploy aturan keamanan `users/{uid}` (biodata & foto profil) dan `reports/{reportId}` | `PASS` | 2026-11-29 | Live di proyek `fauziah-e8ce5` |
| `flutter build apk --debug` | Build APK debug Android | `PASS` (`49.2s`, `build/app/outputs/flutter-apk/app-debug.apk`) | 2026-11-29 | Phase 6 |
| `flutter build apk --release` | Build APK rilis Android universal | `PASS` (`114.1s`, `build/app/outputs/flutter-apk/app-release.apk`, 58.426.917 bytes / 55.7 MB, SHA-256 `421409D8C786BB02C84FD42D5A4594458D4C0B23AB3573A944A3AB86A99506B7`) | 2026-11-29 | Terhubung ke Firebase `fauziah-e8ce5` (`debug` signing config default) |
| `integration_test/app_test.dart` (`E01–E09`) & Emulator Rules (`S01–S16`) | Pengujian perangkat fisik/emulator Android & emulator rules | `NOT RUN` | 2026-11-29 | Belum ada perangkat/emulator Android terhubung & Emulator Suite lokal belum dijalankan |

## Phase 7 — Laporan Kampus Publik & Fitur Notifikasi (1 Des 2026)

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (56 file terformat) | 2026-12-01 | Setelah penambahan modul notifikasi & tab Laporan Kampus |
| `flutter analyze` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 5 info `prefer_initializing_formals`) | 2026-12-01 | Zero errors/warnings dengan `flutter_local_notifications` `22.3.3` |
| `flutter test` | U01–U06, W01–W07, Dark Mode, Edit Biodata, Foto Profil, Laporan Kampus & Notifikasi | `PASS` (14/14 tes lulus) | 2026-12-01 | Termasuk `test/notifications_and_campus_test.dart` (privacy check + cross-role notifications + spy local notif) |
| `firebase deploy --only firestore:rules,firestore:indexes --project fauziah-e8ce5` | Deploy aturan baca laporan publik terautentikasi, aturan `notifications`, & composite indexes | `PASS` | 2026-12-01 | Live di proyek Firebase `fauziah-e8ce5` (Spark Plan) |
| `flutter build apk --release` | Build APK rilis Android dengan `flutter_local_notifications` `22.3.3` & core library desugaring | `PASS` (`181.5s`, `build/app/outputs/flutter-apk/app-release.apk`, 58.971.950 bytes / 56.2 MB, SHA-256 `F4EDDFF0DAFB3F5CA3D4D50A372900012591151390B71A8CE97C7F97967500DF`) | 2026-12-01 | Menggunakan `compileSdk 36` & `POST_NOTIFICATIONS` Android 13+ |
| Uji Perangkat Fisik Android & Emulator Rules (`E01–E09`, `S01–S16`) | Pop-up notifikasi lokal Android nyata & pengujian Firestore live lintas akun | `NOT RUN` | 2026-12-01 | Perlu diuji manual di Android Studio / HP Android setelah menginstal `app-release.apk` terbaru |

## Phase 8 — Rebranding SiPajamma & Penyederhanaan UI (1 Des 2026)

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (56 file terformat, 3 diubah lalu rapi) | 2026-12-01 | Setelah rebranding ke SiPajamma & pembersihan UI Login/Beranda |
| `flutter analyze` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 5 info `prefer_initializing_formals`) | 2026-12-01 | Zero errors/warnings |
| `flutter test` | Seluruh unit & widget test termasuk assert wordmark `SiPajamma` | `PASS` (14/14 tes lulus) | 2026-12-01 | Termasuk penghapusan chip Admin & tombol Kelola Laporan di Dashboard Admin (`screens_widget_test.dart` mengetuk tab `Laporan`) |
| `flutter build apk --release` | Build APK rilis Android SiPajamma (termasuk seluruh pembaruan Dashboard Admin) | `PASS` (`106.5s`, `build/app/outputs/flutter-apk/app-release.apk`, 58.955.102 bytes / 56.2 MB, SHA-256 `79F216D5C75E50801719ADD05C223AF56FBACB1D9A4911123C8D9143660BF495`) | 2026-12-01 | Build rilis SiPajamma terbaru |

## Phase 9 — Fitur Lengkap SiPajamma Unhas (1 Des 2026)

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (60 file terformat, 0 perubahan pada cek akhir) | 2026-12-01 | Role Dosen, Profil ringkas, Anonim, Pill filter, GPS/Google Maps, Bukti Selesai, Logo SVG |
| `flutter analyze` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 5 info `prefer_initializing_formals`) | 2026-12-01 | Zero errors/warnings |
| `flutter test` | Seluruh unit & widget test (termasuk `test/sipajamma_features_test.dart`) | `PASS` (16/16 tes lulus) | 2026-12-01 | Menguji registrasi Dosen NIP/NIDN, guard Admin, Profil ringkas, laporan anonim, GPS & penolakan izin, URL Google Maps, dan bukti penyelesaian wajib Admin |
| `firebase deploy --only firestore:rules,firestore:indexes --project fauziah-e8ce5` | Deploy rules `lecturer`, `isAnonymous`, `latitude`/`longitude`, dan wajib `resolutionPhotoBase64` saat `resolved` | `PASS` | 2026-12-01 | Live di Firebase `fauziah-e8ce5` |
| `flutter build apk --release` | Build APK rilis Android dengan `geolocator`, `url_launcher`, `flutter_map`, `flutter_svg`, & adaptive icon SVG | `PASS` (`439.2s`, `build/app/outputs/flutter-apk/app-release.apk`, 62.274.188 bytes / 59.4 MB, SHA-256 `6FA85025701B1880D07AEDAA5A2573E236CEFFE7E282E4E09B252520E5E482FA`) | 2026-12-01 | Siap diuji di perangkat Android |
| Uji Perangkat Fisik Android (GPS nyata, buka Google Maps, upload kamera, launcher icon) | Uji runtime Android nyata | `NOT RUN` | 2026-12-01 | Belum ada perangkat/emulator Android terhubung selama verifikasi |

## Phase 10 — Pembaruan Profil, Map Picker + Reverse Geocoding & Search/Filter Terpadu (1 Des 2026)

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (61 file terformat, 0 perubahan pada cek akhir) | 2026-12-01 | Profil lengkap (Nomor HP, Fakultas, Prodi, Angkatan), EditBiodata tanpa `(Read-only)` & `Role Pengguna`, Map Picker `geocoding` + `address`, serta Search/Filter terpadu |
| `flutter analyze --no-pub` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 5 info `prefer_initializing_formals`) | 2026-12-01 | Zero errors/warnings |
| `flutter test --no-pub` | Seluruh unit & widget test (16/16 tes) | `PASS` (16/16 tes lulus) | 2026-12-01 | Menguji `Pilih Lokasi pada Peta`, *reverse geocoding* `address`, pencarian deskripsi case-insensitive, filter kategori bottom sheet, hasil hitung, Reset Filter, Profil lengkap, dan EditBiodata |
| `firebase deploy --only firestore:rules --project fauziah-e8ce5` | Deploy validasi field opsional `address` di `reports/{reportId}` | `PASS` | 2026-12-01 | Live di Firebase `fauziah-e8ce5` |
| `flutter build apk --release` | Build APK rilis Android final | `PASS` (`389.8s`, `build/app/outputs/flutter-apk/app-release.apk`, 62.569.308 bytes / 59.7 MB, SHA-256 `228F73DCAF9023D29DE37B182834D1A1FAC7F45871A887BA979079888DB0C306`) | 2026-12-01 | Termasuk `geocoding` `5.0.1` |
| Uji Perangkat Fisik Android (*reverse geocoding* online nyata & *drag* marker sentuh) | Uji runtime Android nyata | `NOT RUN` | 2026-12-01 | Belum ada perangkat/emulator Android terhubung selama verifikasi |

## Phase 11 — Logo Resmi SiPajamma (PNG Transparan, Mode Gelap, Launcher Android & Metadata) (1 Des 2026)

| ID / Perintah | Cakupan | Hasil | Tanggal | Catatan |
|---|---|---|---|---|
| `dart format .` | Format seluruh berkas Dart proyek | `PASS` (61 file terformat, 0 perubahan pada cek akhir) | 2026-12-01 | Pembaruan `AppLogo` (full/dark/compact/icon), `LoginScreen`, `RegisterScreen`, `SplashScreen`, `StudentDashboard`, `AdminDashboard` |
| `flutter analyze --no-pub --no-fatal-infos` | Analisis statis seluruh proyek | `PASS` (0 error, 0 warning, 5 info bawaan `prefer_initializing_formals` di berkas lain) | 2026-12-01 | Zero errors/warnings |
| `flutter test --no-pub` | Seluruh unit & widget test (17/17 tes) | `PASS` (17/17 tes lulus) | 2026-12-01 | Termasuk verifikasi asset switching Light (`logo-full.png`), Dark (`logo-full-dark.png`), & Icon (`logo-icon.png`) |
| `flutter build apk --release` | Build APK rilis Android final | `PASS` (`100.0s`, `build/app/outputs/flutter-apk/app-release.apk`, 63.837.145 bytes / 60.9 MB, SHA-256 `B6D1F36048722509726AC300AD9044F8B64DB065AC592690549CCC67684F0B23`) | 2026-12-01 | Sudah termasuk logo PNG transparan & adaptive launcher icon Android |
| Uji Perangkat Fisik / Emulator Android | Uji runtime visual logo di perangkat Android nyata | `NOT RUN` | 2026-12-01 | Belum ada perangkat/emulator Android (`windows/` runner juga tidak ada di proyek) |
