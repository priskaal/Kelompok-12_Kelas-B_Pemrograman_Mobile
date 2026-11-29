import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'bento_block.dart';

/// City search bar with submit button, clear icon, and inline validation.
class CitySearchField extends StatelessWidget {
  const CitySearchField({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.validationMessage,
    this.isBusy = false,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;
  final String? validationMessage;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.udaraColors;

    return BentoBlock(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    return TextField(
                      controller: controller,
                      enabled: !isBusy,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                        color: colors.onInversePrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      onSubmitted: (_) {
                        FocusScope.of(context).unfocus();
                        onSubmitted();
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari kota, mis. Jakarta',
                        hintStyle: TextStyle(
                          color: colors.onInverseSecondary,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: colors.inverseCard,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colors.onInverseSecondary,
                        ),
                        suffixIcon: value.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Hapus teks kota',
                                onPressed: isBusy
                                    ? null
                                    : () => controller.clear(),
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: colors.onInverseSecondary,
                                ),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: colors.outlineSubtle),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: colors.outlineSubtle),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: colors.accentLavender,
                            width: 1.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: isBusy
                      ? null
                      : () {
                          FocusScope.of(context).unfocus();
                          onSubmitted();
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accentLavender,
                    foregroundColor: colors.onAccentLavender,
                    disabledBackgroundColor: colors.segmentTrack,
                    disabledForegroundColor: colors.onBlockSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: const Text(
                    'Cari',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          if (validationMessage != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                validationMessage!,
                style: const TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
