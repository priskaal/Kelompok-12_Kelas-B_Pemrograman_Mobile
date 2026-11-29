import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/air_quality_repository.dart';
import 'presentation/screens/aqi_guide_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/settings_screen.dart';

/// Root application widget handling persisted theme mode, initial city restore,
/// and the photo-inspired floating capsule navigation bar.
class UdaraDiSanaApp extends StatefulWidget {
  const UdaraDiSanaApp({super.key, required this.repository});

  final AirQualityRepository repository;

  @override
  State<UdaraDiSanaApp> createState() => _UdaraDiSanaAppState();
}

class _UdaraDiSanaAppState extends State<UdaraDiSanaApp> {
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();

  int _selectedIndex = 0;
  ThemeMode _themeMode = ThemeMode.system;
  String? _savedCity;
  bool _preferencesReady = false;

  @override
  void initState() {
    super.initState();
    _loadInitialPreferences();
  }

  Future<void> _loadInitialPreferences() async {
    final results = await Future.wait<Object?>([
      widget.repository.loadThemeMode(),
      widget.repository.loadLastSearchedCity(),
    ]);
    if (!mounted) return;
    setState(() {
      _themeMode = results[0] as ThemeMode;
      _savedCity = results[1] as String?;
      _preferencesReady = true;
    });
  }

  Future<void> _handleThemeChanged(ThemeMode mode) async {
    setState(() {
      _themeMode = mode;
    });
    await widget.repository.saveThemeMode(mode);
  }

  Future<void> _handleClearSavedCity() async {
    await widget.repository.clearLastSearchedCity();
    if (!mounted) return;
    setState(() {
      _savedCity = null;
      _selectedIndex = 0;
    });
    _homeKey.currentState?.resetToInitial();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'udaradisana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: !_preferencesReady
          ? const _BootstrapScreen()
          : Scaffold(
              extendBody: true,
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  HomeScreen(
                    key: _homeKey,
                    repository: widget.repository,
                    initialSavedCity: _savedCity,
                    onSavedCityChanged: (city) {
                      if (!mounted) return;
                      setState(() {
                        _savedCity = city;
                      });
                    },
                  ),
                  const AqiGuideScreen(),
                  SettingsScreen(
                    themeMode: _themeMode,
                    onThemeModeChanged: _handleThemeChanged,
                    savedCity: _savedCity,
                    onClearSavedCity: _handleClearSavedCity,
                  ),
                ],
              ),
              bottomNavigationBar: _CapsuleBottomNav(
                selectedIndex: _selectedIndex,
                onSelect: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
            ),
    );
  }
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: colors.accentLavender),
      ),
    );
  }
}

/// Floating dark-teal & lavender capsule navigation bar inspired by the photo.
class _CapsuleBottomNav extends StatelessWidget {
  const _CapsuleBottomNav({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: colors.blockSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colors.outlineSubtle.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavCapsuleSegment(
                  icon: Icons.air_rounded,
                  label: 'Beranda',
                  selected: selectedIndex == 0,
                  onTap: () => onSelect(0),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _NavCapsuleSegment(
                  icon: Icons.menu_book_rounded,
                  label: 'Panduan AQI',
                  selected: selectedIndex == 1,
                  onTap: () => onSelect(1),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _NavCapsuleSegment(
                  icon: Icons.tune_rounded,
                  label: 'Pengaturan',
                  selected: selectedIndex == 2,
                  onTap: () => onSelect(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCapsuleSegment extends StatelessWidget {
  const _NavCapsuleSegment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? colors.accentLavender : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? colors.onAccentLavender
                          : colors.onBlockSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        color: selected
                            ? colors.onAccentLavender
                            : colors.onBlockSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
