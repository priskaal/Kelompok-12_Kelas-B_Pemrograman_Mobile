import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/core/theme/theme_provider.dart';
import 'package:fixcampus/core/widgets/role_shell.dart';
import 'package:fixcampus/core/widgets/state_views.dart';
import 'package:fixcampus/features/auth/models/app_user.dart';
import 'package:fixcampus/features/auth/providers/auth_provider.dart';
import 'package:fixcampus/features/profile/widgets/profile_avatar.dart';

/// STU-05 / ADM-04: Redesigned shared Profile screen (Owner: Member 2).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  /// Test hook to simulate selecting & cropping a base64 photo without native channels.
  @visibleForTesting
  static Future<String?> Function()? debugPhotoPicker;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  bool _isProcessingPhoto = false;

  Future<void> _openPhotoOptions(AppUser user) async {
    if (_isProcessingPhoto || context.read<AuthProvider>().isBusy) return;

    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Foto'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_PhotoAction.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_PhotoAction.gallery),
              ),
              if (user.hasProfilePhoto)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(sheetContext).colorScheme.error,
                  ),
                  title: Text(
                    'Hapus Foto Profil',
                    style: TextStyle(
                      color: Theme.of(sheetContext).colorScheme.error,
                    ),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_PhotoAction.remove),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.close_rounded),
                title: const Text('Batal'),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );

    if (action == null || !mounted) return;

    if (action == _PhotoAction.remove) {
      await _removePhoto();
      return;
    }

    await _pickCropPreviewAndSave(
      action == _PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
    );
  }

  Future<void> _removePhoto() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus foto profil?'),
        content: const Text(
          'Avatar akan kembali menggunakan inisial nama Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfilePhoto(null);
    if (!mounted) return;
    _showSnack(
      ok
          ? 'Foto profil berhasil dihapus.'
          : (auth.errorMessage ?? 'Gagal menghapus foto profil.'),
    );
  }

  Future<void> _pickCropPreviewAndSave(ImageSource source) async {
    setState(() => _isProcessingPhoto = true);
    try {
      String? encoded;
      Uint8List? previewBytes;

      if (ProfileScreen.debugPhotoPicker != null) {
        encoded = await ProfileScreen.debugPhotoPicker!();
        if (encoded != null) {
          previewBytes = base64Decode(encoded);
        }
      } else {
        final picked = await _picker.pickImage(source: source);
        if (picked == null || !mounted) return;

        final pathLower = picked.path.toLowerCase();
        if (pathLower.isNotEmpty &&
            !pathLower.endsWith('.jpg') &&
            !pathLower.endsWith('.jpeg') &&
            !pathLower.endsWith('.png') &&
            !pathLower.endsWith('.webp')) {
          _showSnack('Format gambar harus JPG, JPEG, atau PNG.');
          return;
        }

        final originalBytes = await picked.readAsBytes();
        if (originalBytes.length > 5 * 1024 * 1024) {
          _showSnack('Ukuran file maksimal 5 MB.');
          return;
        }

        if (!mounted) return;
        final theme = Theme.of(context);
        final cropped = await ImageCropper().cropImage(
          sourcePath: picked.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
          maxWidth: 512,
          maxHeight: 512,
          compressQuality: 65,
          compressFormat: ImageCompressFormat.jpg,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Potong Foto Profil',
              toolbarColor: theme.colorScheme.surface,
              toolbarWidgetColor: theme.colorScheme.onSurface,
              activeControlsWidgetColor: theme.colorScheme.primary,
              lockAspectRatio: true,
              initAspectRatio: CropAspectRatioPreset.square,
            ),
          ],
        );
        if (cropped == null || !mounted) return;

        previewBytes = await cropped.readAsBytes();
        encoded = base64Encode(previewBytes);
      }

      if (encoded == null || previewBytes == null || !mounted) return;
      if (encoded.length > 340000) {
        _showSnack('Hasil foto masih terlalu besar. Pilih foto lain.');
        return;
      }

      if (mounted) setState(() => _isProcessingPhoto = false);

      final saveConfirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pratinjau Foto Profil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundImage: MemoryImage(previewBytes!),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('Gunakan foto ini sebagai foto profil Anda?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Simpan Foto'),
            ),
          ],
        ),
      );
      if (saveConfirmed != true || !mounted) return;

      final auth = context.read<AuthProvider>();
      final ok = await auth.updateProfilePhoto(encoded);
      if (!mounted) return;
      _showSnack(
        ok
            ? 'Foto profil berhasil diperbarui.'
            : (auth.errorMessage ?? 'Gagal mengunggah foto profil.'),
      );
    } catch (_) {
      if (mounted) {
        _showSnack(
          'Gagal mengakses kamera atau galeri. Periksa izin aplikasi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessingPhoto = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _showReportingGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Panduan Pelaporan'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. Mahasiswa mengirim laporan kerusakan fasilitas beserta lokasi, deskripsi, dan foto.',
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              '2. Admin memeriksa antrean laporan dan memperbarui status: Diterima → Diproses → Selesai.',
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              '3. Mahasiswa dapat memantau progres penanganan secara langsung dari menu Laporan.',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isMockMode = context.watch<bool>();

    final user = auth.user;
    final isAdmin = user?.isAdmin ?? false;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return RoleShell(
      currentIndex: 2,
      onDestinationSelected: (index) {
        if (index == 0) {
          context.go(isAdmin ? AppRoutes.adminHome : AppRoutes.studentHome);
        }
        if (index == 1) {
          context.go(
            isAdmin ? AppRoutes.adminReports : AppRoutes.studentReports,
          );
        }
      },
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          // Ringkasan Profil (Foto, NIM / NIP-NIDN, Nama, Email)
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ProfileAvatar(
                            user: user,
                            radius: 34,
                            showCameraBadge: true,
                            onTap: user == null
                                ? null
                                : () => _openPhotoOptions(user),
                          ),
                          if (_isProcessingPhoto || auth.isBusy)
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.preferredName ?? '-',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? '-',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Informasi Profil', style: textTheme.titleLarge),
                      TextButton(
                        onPressed: user == null
                            ? null
                            : () => context.push(
                                isAdmin
                                    ? AppRoutes.adminEditBiodata
                                    : AppRoutes.studentEditBiodata,
                              ),
                        child: const Text('Ubah'),
                      ),
                    ],
                  ),
                ),
                _BiodataRow(
                  icon: Icons.badge_outlined,
                  label: user?.academicIdentifierLabel ?? 'NIM',
                  value: (user?.academicIdentifier?.isNotEmpty == true)
                      ? user!.academicIdentifier!
                      : 'Belum diisi',
                ),
                const Divider(),
                _BiodataRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama',
                  value: (user?.name.isNotEmpty == true)
                      ? user!.name
                      : 'Belum diisi',
                ),
                const Divider(),
                _BiodataRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: (user?.email.isNotEmpty == true)
                      ? user!.email
                      : 'Belum diisi',
                ),
                const Divider(),
                _BiodataRow(
                  icon: Icons.phone_outlined,
                  label: 'Nomor Telepon',
                  value: (user?.phoneNumber?.isNotEmpty == true)
                      ? user!.phoneNumber!
                      : 'Belum diisi',
                ),
                if (user?.isStudent ?? true) ...[
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Fakultas',
                    value: (user?.faculty?.isNotEmpty == true)
                        ? user!.faculty!
                        : 'Belum diisi',
                  ),
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.school_outlined,
                    label: 'Program Studi',
                    value: (user?.studyProgram?.isNotEmpty == true)
                        ? user!.studyProgram!
                        : 'Belum diisi',
                  ),
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.calendar_month_outlined,
                    label: 'Angkatan',
                    value: user?.entryYear != null
                        ? '${user!.entryYear}'
                        : 'Belum diisi',
                  ),
                ] else if (user!.isLecturer) ...[
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Fakultas',
                    value: (user.faculty?.isNotEmpty == true)
                        ? user.faculty!
                        : 'Belum diisi',
                  ),
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.apartment_outlined,
                    label: 'Departemen / Program Studi',
                    value: (user.department?.isNotEmpty == true)
                        ? user.department!
                        : 'Belum diisi',
                  ),
                ] else ...[
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.work_outline_rounded,
                    label: 'Jabatan',
                    value: (user.position?.isNotEmpty == true)
                        ? user.position!
                        : 'Belum diisi',
                  ),
                  const Divider(),
                  _BiodataRow(
                    icon: Icons.apartment_outlined,
                    label: 'Unit Kerja / Divisi',
                    value: (user.department?.isNotEmpty == true)
                        ? user.department!
                        : 'Belum diisi',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // D. Pengaturan Akun
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    themeProvider.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_outlined,
                  ),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text(
                    'Sesuaikan tampilan agar nyaman di malam hari',
                  ),
                  value: themeProvider.isDarkMode,
                  onChanged: themeProvider.toggleDarkMode,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Panduan Pelaporan'),
                  subtitle: const Text('Alur pelaporan dan status penanganan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showReportingGuide(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Tentang SiPajamma'),
                  subtitle: Text(
                    isMockMode
                        ? 'Versi 1.0.0 • Mode Pengembangan (Mock)'
                        : 'Versi 1.0.0 • Terhubung ke Cloud Firebase',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // E. Logout
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
            ),
            onPressed: auth.isBusy
                ? null
                : () async {
                    final confirmed = await showLogoutConfirmationDialog(
                      context,
                    );
                    if (confirmed && context.mounted) {
                      await context.read<AuthProvider>().signOut();
                    }
                  },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

enum _PhotoAction { camera, gallery, remove }

class _BiodataRow extends StatelessWidget {
  const _BiodataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
