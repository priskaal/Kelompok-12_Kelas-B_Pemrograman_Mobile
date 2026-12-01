# Pembagian Tugas Tim FixCampus (4 Anggota)

Repositori tunggal: `fixcampus` (`main` untuk rilis stabil, `develop` untuk integrasi).

| Anggota | Branch Utama | Kepemilikan Modul | Status |
|---|---|---|---|
| **1 — Auth & Security** | `feature/auth` | `firebase_options.dart`, `features/auth/*`, `firestore.rules`, `firestore.indexes.json`, setup proyek Firebase, tes keamanan negatif | Kontrak & mock siap (Phase A) |
| **2 — Student Experience** | `feature/student` | `features/reports/screens/student/*`, `features/profile/*`, form & widget test mahasiswa | Kerangka layar siap (Phase A) |
| **3 — Reports & Admin** | `feature/admin-reports` | `features/reports/models/*`, `features/reports/data/*`, `features/reports/providers/*`, `features/reports/widgets/*`, `features/reports/screens/shared/*`, `features/reports/screens/admin/*`, unit test laporan | Kontrak, mock & kerangka siap (Phase A) |
| **4 — Foundation & Integration** | `feature/integration-testing` | `main.dart`, `app.dart`, `core/*`, `integration_test/*`, `docs/*`, build & verifikasi APK rilis | Fondasi Phase A selesai |

## Aturan Kolaborasi
- Branch baru dibuat dari `develop` terbaru setelah fondasi digabungkan.
- Jangan mengubah `pubspec.yaml`, `lib/app.dart`, atau `lib/core/router/app_router.dart` secara bersamaan tanpa persetujuan pemilik.
- Commit dilakukan mandiri oleh masing-masing anggota menggunakan akun GitHub pribadi setelah review kode dan tes lulus.
