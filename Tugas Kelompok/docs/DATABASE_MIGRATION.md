# Panduan Migrasi Database SiPajamma (Backward-Compatible)

Aplikasi **SiPajamma** menggunakan Cloud Firestore (`users/{uid}`, `reports/{reportId}`, `notifications/{notifId}`) dengan pendekatan **additive / backward-compatible**, sehingga akun dan laporan lama tetap berfungsi tanpa downtime.

## 1. Perubahan Skema Koleksi Firestore

### Koleksi `users/{uid}`
- **`role`**: nilai valid diperluas menjadi `'student' | 'lecturer' | 'admin'` (`lecturer` = **Dosen**). Registrasi publik hanya mengizinkan `'student'` atau `'lecturer'`.
- **`studentId`** (`string?`): NIM Mahasiswa.
- **`lecturerId`** (`string?`, baru): NIP / NIDN Dosen.

### Koleksi `reports/{reportId}`
- **`isAnonymous`** (`bool`, opsional, default `false` saat dibaca): jika `true`, nama pelapor ditampilkan sebagai `"Anonim"` kepada pengguna lain; Admin tetap dapat melihat identitas asli di balik `userId` untuk akuntabilitas.
- **`latitude`** (`number?`, `-90..90`) & **`longitude`** (`number?`, `-180..180`): koordinat lokasi Google Maps opsional.
- **`address`** (`string?`, 2..240 karakter): alamat hasil *reverse geocoding* dari koordinat lokasi yang dipilih pelapor.
- **`resolutionPhotoBase64`** (`string?`, <= 450.000 karakter base64): foto bukti penyelesaian dari Admin (wajib saat mengubah status ke `'resolved'`).

## 2. Langkah Migrasi Yang Perlu Dijalankan

1. **Deploy Aturan Keamanan & Indeks Firestore**:
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes --project fauziah-e8ce5
   ```
   Pastikan rules terbaru di `firestore.rules` sudah aktif agar:
   - Akun `lecturer` (Dosen) dapat mendaftar, membaca/mengirim laporan, serta mengakses notifikasi.
   - Pelaporan `isAnonymous`, `latitude`, `longitude` tervalidasi di server.
   - Perubahan status laporan ke `resolved` oleh Admin mewajibkan `resolutionPhotoBase64`.

2. **Backfill Data Eksisting (Opsional — Aman Tanpa Downtime)**:
   - Model `FacilityReport` dan `AppUser` di klien otomatis memberikan fallback aman (`isAnonymous: false`, koordinat `null`, `lecturerId: null`).
   - Jika ingin menormalisasi dokumen laporan lama di Firebase Console / script Admin SDK agar eksplisit memiliki `isAnonymous: false`, jalankan query batch untuk setiap dokumen pada `reports` yang belum memiliki field `isAnonymous`, lalu `update({ isAnonymous: false })`.
   - Akun Dosen yang sebelumnya dibuat manual sebagai `'student'` dapat diubah field `role` menjadi `'lecturer'` dan ditambahkan field `lecturerId` melalui Firebase Console (Authentication + Firestore `users/{uid}`).
