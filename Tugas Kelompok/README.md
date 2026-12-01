# FixCampus

**Better Campus. Better Experience.**

Aplikasi Android berbasis Flutter untuk pelaporan kerusakan fasilitas kampus oleh mahasiswa dan pelacakan penanganan oleh administrator fasilitas.

## Teknologi & Versi Terpasang
- **Flutter SDK:** `3.47.2` (channel `stable`)
- **Dart SDK:** `3.13.2`
- **Target Platform:** Android (`com.fixcampus.fixcampus`)
- **State Management:** `provider`
- **Navigasi:** `go_router`
- **Lokalisasi Tanggal:** `intl` (`id_ID`)
- **Backend Cloud (Phase C):** Firebase Authentication & Cloud Firestore

## Arsitektur Singkat
Alur data: `Screen -> Provider -> Repository Interface -> Mock / Firebase Implementation`.

- `lib/core/` — Tema Material 3, token warna/spasi, validator, formatter tanggal, router, dan widget bersama.
- `lib/features/auth/` — Model `AppUser`, `AuthRepository` (+ `MockAuthRepository`), `AuthProvider`, serta layar Splash/Login/Register.
- `lib/features/reports/` — Model `FacilityReport`, `ReportRepository` (+ `MockReportRepository`), `ReportProvider`, layar Mahasiswa, Admin, dan Detail.
- `lib/features/profile/` — Layar Profil bersama dan konfirmasi keluar.

## Menjalankan Proyek
### Mode Pengembangan Mock (tanpa Firebase)
```powershell
flutter pub get
flutter analyze
flutter test
flutter run -t lib/main_dev.dart
```

### Mode Produksi / Rilis Firebase
1. Buat satu proyek Firebase bersama di Firebase Console, aktifkan **Email/Password** di Firebase Authentication, dan buat database **Cloud Firestore**.
2. Jalankan konfigurasi FlutterFire dari root proyek:
```powershell
firebase login
flutterfire configure --platforms=android
```
3. Deploy rules & index setelah direview:
```powershell
firebase deploy --only firestore:rules,firestore:indexes --project <PROJECT_ID>
```
4. Buat akun admin melalui Firebase Console (Authentication + dokumen `users/{uid}` dengan `role: "admin"`), lalu build APK rilis:
```powershell
flutter build apk --release
```

## Tim & Kepemilikan
Lihat pembagian modul dan cabang Git di [docs/TEAM_TASKS.md](docs/TEAM_TASKS.md).
