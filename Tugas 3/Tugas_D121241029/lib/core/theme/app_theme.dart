import 'package:flutter/material.dart';

/// Custom theme tokens inspired by a modular dark-teal and lavender bento UI,
/// supporting both Light and Dark Material 3 themes with accessible contrast.
@immutable
class UdaraColors extends ThemeExtension<UdaraColors> {
  const UdaraColors({
    required this.canvas,
    required this.blockSurface,
    required this.blockElevated,
    required this.onBlockPrimary,
    required this.onBlockSecondary,
    required this.inverseCard,
    required this.onInversePrimary,
    required this.onInverseSecondary,
    required this.accentLavender,
    required this.onAccentLavender,
    required this.segmentTrack,
    required this.outlineSubtle,
  });

  final Color canvas;
  final Color blockSurface;
  final Color blockElevated;
  final Color onBlockPrimary;
  final Color onBlockSecondary;
  final Color inverseCard;
  final Color onInversePrimary;
  final Color onInverseSecondary;
  final Color accentLavender;
  final Color onAccentLavender;
  final Color segmentTrack;
  final Color outlineSubtle;

  static const UdaraColors light = UdaraColors(
    canvas: Color(0xFFF3F6F5),
    blockSurface: Color(0xFF081C1F),
    blockElevated: Color(0xFF102B2F),
    onBlockPrimary: Color(0xFFF4F7F6),
    onBlockSecondary: Color(0xFF9AB0B3),
    inverseCard: Color(0xFFFFFFFF),
    onInversePrimary: Color(0xFF081C1F),
    onInverseSecondary: Color(0xFF4C6367),
    accentLavender: Color(0xFFC8C3FA),
    onAccentLavender: Color(0xFF081C1F),
    segmentTrack: Color(0xFF1A383D),
    outlineSubtle: Color(0xFFD5E0DF),
  );

  static const UdaraColors dark = UdaraColors(
    canvas: Color(0xFF051214),
    blockSurface: Color(0xFF0B2226),
    blockElevated: Color(0xFF133136),
    onBlockPrimary: Color(0xFFF1F5F9),
    onBlockSecondary: Color(0xFF9EB3B7),
    inverseCard: Color(0xFF122E33),
    onInversePrimary: Color(0xFFF1F5F9),
    onInverseSecondary: Color(0xFFA8BCC0),
    accentLavender: Color(0xFFC8C3FA),
    onAccentLavender: Color(0xFF081C1F),
    segmentTrack: Color(0xFF1E4248),
    outlineSubtle: Color(0xFF23474D),
  );

  @override
  UdaraColors copyWith({
    Color? canvas,
    Color? blockSurface,
    Color? blockElevated,
    Color? onBlockPrimary,
    Color? onBlockSecondary,
    Color? inverseCard,
    Color? onInversePrimary,
    Color? onInverseSecondary,
    Color? accentLavender,
    Color? onAccentLavender,
    Color? segmentTrack,
    Color? outlineSubtle,
  }) {
    return UdaraColors(
      canvas: canvas ?? this.canvas,
      blockSurface: blockSurface ?? this.blockSurface,
      blockElevated: blockElevated ?? this.blockElevated,
      onBlockPrimary: onBlockPrimary ?? this.onBlockPrimary,
      onBlockSecondary: onBlockSecondary ?? this.onBlockSecondary,
      inverseCard: inverseCard ?? this.inverseCard,
      onInversePrimary: onInversePrimary ?? this.onInversePrimary,
      onInverseSecondary: onInverseSecondary ?? this.onInverseSecondary,
      accentLavender: accentLavender ?? this.accentLavender,
      onAccentLavender: onAccentLavender ?? this.onAccentLavender,
      segmentTrack: segmentTrack ?? this.segmentTrack,
      outlineSubtle: outlineSubtle ?? this.outlineSubtle,
    );
  }

  @override
  UdaraColors lerp(ThemeExtension<UdaraColors>? other, double t) {
    if (other is! UdaraColors) return this;
    return UdaraColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      blockSurface: Color.lerp(blockSurface, other.blockSurface, t)!,
      blockElevated: Color.lerp(blockElevated, other.blockElevated, t)!,
      onBlockPrimary: Color.lerp(onBlockPrimary, other.onBlockPrimary, t)!,
      onBlockSecondary: Color.lerp(
        onBlockSecondary,
        other.onBlockSecondary,
        t,
      )!,
      inverseCard: Color.lerp(inverseCard, other.inverseCard, t)!,
      onInversePrimary: Color.lerp(
        onInversePrimary,
        other.onInversePrimary,
        t,
      )!,
      onInverseSecondary: Color.lerp(
        onInverseSecondary,
        other.onInverseSecondary,
        t,
      )!,
      accentLavender: Color.lerp(accentLavender, other.accentLavender, t)!,
      onAccentLavender: Color.lerp(
        onAccentLavender,
        other.onAccentLavender,
        t,
      )!,
      segmentTrack: Color.lerp(segmentTrack, other.segmentTrack, t)!,
      outlineSubtle: Color.lerp(outlineSubtle, other.outlineSubtle, t)!,
    );
  }
}

extension UdaraThemeContext on BuildContext {
  UdaraColors get udaraColors =>
      Theme.of(this).extension<UdaraColors>() ?? UdaraColors.light;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _buildTheme(
    brightness: Brightness.light,
    colors: UdaraColors.light,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF087F8C),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFFC8C3FA),
      onSecondary: Color(0xFF081C1F),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF081C1F),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
    ),
  );

  static ThemeData dark() => _buildTheme(
    brightness: Brightness.dark,
    colors: UdaraColors.dark,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF5EEAD4),
      onPrimary: Color(0xFF081C1F),
      secondary: Color(0xFFC8C3FA),
      onSecondary: Color(0xFF081C1F),
      surface: Color(0xFF0B2226),
      onSurface: Color(0xFFF1F5F9),
      error: Color(0xFFF87171),
      onError: Color(0xFF081C1F),
    ),
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required UdaraColors colors,
    required ColorScheme colorScheme,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.canvas,
      dividerColor: colors.outlineSubtle,
      extensions: [colors],
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 60,
          fontWeight: FontWeight.w500,
          letterSpacing: -2.0,
          height: 1.0,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.5,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 15, height: 1.45),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        labelSmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
