import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/bento_block.dart';

/// Settings screen for theme mode, saved city management, and app details.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.savedCity,
    required this.onClearSavedCity,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final String? savedCity;
  final Future<void> Function() onClearSavedCity;

  Future<void> _confirmClearCity(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus kota tersimpan?'),
          content: Text(
            'Kota "$savedCity" akan dihapus dari penyimpanan lokal dan beranda kembali ke tampilan awal.',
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
        );
      },
    );

    if (confirmed == true) {
      await onClearSavedCity();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;
    final hasSavedCity = savedCity != null && savedCity!.trim().isNotEmpty;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
        children: [
          BentoBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PREFERENSI',
                  style: TextStyle(
                    color: colors.accentLavender,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pengaturan',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: colors.onBlockPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          BentoBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema Tampilan',
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih tampilan mengikuti sistem, mode terang, atau mode gelap.',
                  style: TextStyle(
                    color: colors.onBlockSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ThemeChoiceChip(
                      label: 'Sistem',
                      icon: Icons.brightness_auto_rounded,
                      selected: themeMode == ThemeMode.system,
                      onSelected: () => onThemeModeChanged(ThemeMode.system),
                    ),
                    _ThemeChoiceChip(
                      label: 'Terang',
                      icon: Icons.light_mode_rounded,
                      selected: themeMode == ThemeMode.light,
                      onSelected: () => onThemeModeChanged(ThemeMode.light),
                    ),
                    _ThemeChoiceChip(
                      label: 'Gelap',
                      icon: Icons.dark_mode_rounded,
                      selected: themeMode == ThemeMode.dark,
                      onSelected: () => onThemeModeChanged(ThemeMode.dark),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          BentoBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kota Tersimpan',
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasSavedCity ? savedCity! : 'Belum ada kota yang tersimpan.',
                  style: TextStyle(
                    color: hasSavedCity
                        ? colors.accentLavender
                        : colors.onBlockSecondary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: hasSavedCity
                        ? () => _confirmClearCity(context)
                        : null,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Hapus kota tersimpan'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.onBlockPrimary,
                      disabledForegroundColor: colors.onBlockSecondary
                          .withValues(alpha: 0.45),
                      side: BorderSide(
                        color: hasSavedCity
                            ? colors.accentLavender
                            : colors.segmentTrack,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          BentoBlock(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang ${ApiConfig.appName}',
                  style: TextStyle(
                    color: colors.onBlockPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Versi ${ApiConfig.appVersion} • Pemantau indeks kualitas udara berbasis kota menggunakan data publik World Air Quality Index (WAQI).',
                  style: TextStyle(
                    color: colors.onBlockSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChoiceChip extends StatelessWidget {
  const _ThemeChoiceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return SizedBox(
      height: 48,
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        avatar: Icon(
          icon,
          size: 18,
          color: selected ? colors.onAccentLavender : colors.onBlockPrimary,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: selected ? colors.onAccentLavender : colors.onBlockPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        selectedColor: colors.accentLavender,
        backgroundColor: colors.blockElevated,
        side: BorderSide(
          color: selected ? colors.accentLavender : colors.segmentTrack,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}
