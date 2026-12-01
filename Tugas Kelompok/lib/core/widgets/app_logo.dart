import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// SiPajamma official brand logo widget supporting full vertical lockup,
/// compact horizontal navbar lockup, and icon-only mark with Light/Dark assets.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 96,
    this.showWordmark = true,
    this.compact = false,
  });

  final double size;
  final bool showWordmark;
  final bool compact;

  static const Color _lightSiColor = Color(0xFF1E293B);
  static const Color _darkSiColor = Color(0xFFF8FAFC);
  static const Color _pajammaRed = Color(0xFFB80C26);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    if (!showWordmark) {
      return Semantics(
        label: 'Logo SiPajamma',
        child: Image.asset(
          'assets/branding/logo-icon.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }

    if (compact) {
      return Semantics(
        label: 'SiPajamma',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/branding/logo-icon.png',
              width: size,
              height: size,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            Flexible(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                  children: [
                    TextSpan(
                      text: 'Si',
                      style: TextStyle(
                        color: isDark ? _darkSiColor : _lightSiColor,
                      ),
                    ),
                    const TextSpan(
                      text: 'Pajamma',
                      style: TextStyle(color: _pajammaRed),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final fullAsset = isDark
        ? 'assets/branding/logo-full-dark.png'
        : 'assets/branding/logo-full.png';

    return Semantics(
      label: 'SiPajamma',
      child: Image.asset(
        fullAsset,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
