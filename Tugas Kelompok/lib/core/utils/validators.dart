/// Form field validators matching FixCampus business rules (§2.2).
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Nama lengkap wajib diisi.';
    if (trimmed.length < 2) return 'Nama minimal 2 karakter.';
    if (trimmed.length > 80) return 'Nama maksimal 80 karakter.';
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email wajib diisi.';
    if (!_emailRegex.hasMatch(trimmed)) return 'Format email tidak valid.';
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Kata sandi wajib diisi.';
    if (raw.length < 8) return 'Kata sandi minimal 8 karakter.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Konfirmasi kata sandi wajib diisi.';
    if (raw != original) return 'Konfirmasi kata sandi tidak cocok.';
    return null;
  }

  static String? reportTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Judul laporan wajib diisi.';
    if (trimmed.length < 5) return 'Judul minimal 5 karakter.';
    if (trimmed.length > 100) return 'Judul maksimal 100 karakter.';
    return null;
  }

  static String? reportLocation(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Lokasi fasilitas wajib diisi.';
    if (trimmed.length < 3) return 'Lokasi minimal 3 karakter.';
    if (trimmed.length > 120) return 'Lokasi maksimal 120 karakter.';
    return null;
  }

  static String? reportDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Deskripsi kerusakan wajib diisi.';
    if (trimmed.length < 10) return 'Deskripsi minimal 10 karakter.';
    if (trimmed.length > 1000) return 'Deskripsi maksimal 1000 karakter.';
    return null;
  }

  static String? optionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final digits = trimmed.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (!RegExp(r'^[0-9]{8,15}$').hasMatch(digits)) {
      return 'Nomor telepon harus 8–15 digit angka.';
    }
    return null;
  }

  static String? optionalAcademicId(String? value, {String label = 'ID'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^[A-Za-z0-9\-\.]{5,25}$').hasMatch(trimmed)) {
      return '$label harus 5–25 karakter huruf/angka.';
    }
    return null;
  }

  static String? requiredAcademicId(
    String? value, {
    required String label,
    int minLength = 5,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label wajib diisi.';
    if (!RegExp(r'^[A-Za-z0-9\-\.]+$').hasMatch(trimmed) ||
        trimmed.length < minLength ||
        trimmed.length > 25) {
      return '$label harus $minLength–25 karakter huruf/angka.';
    }
    return null;
  }

  static String? optionalEntryYear(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final year = int.tryParse(trimmed);
    final maxYear = DateTime.now().year + 1;
    if (year == null || year < 1990 || year > maxYear) {
      return 'Angkatan harus antara 1990 dan $maxYear.';
    }
    return null;
  }
}
