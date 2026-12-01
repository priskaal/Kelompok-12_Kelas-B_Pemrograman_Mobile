import 'package:flutter/material.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/features/reports/models/facility_report.dart';

import 'status_filter_bar.dart';

/// Unified rounded search bar, status pills, category bottom-sheet filter,
/// result count, and Reset Filter bar shared across report list screens.
class ReportSearchFilterHeader extends StatelessWidget {
  const ReportSearchFilterHeader({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.searchHint,
    required this.onSearchChanged,
    required this.selectedStatus,
    required this.onStatusSelected,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onResetFilters,
    required this.resultCount,
    required this.totalCount,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final ReportStatus? selectedStatus;
  final ValueChanged<ReportStatus?> onStatusSelected;
  final ReportCategory? selectedCategory;
  final ValueChanged<ReportCategory?> onCategorySelected;
  final VoidCallback onResetFilters;
  final int resultCount;
  final int totalCount;

  bool get _hasActiveFilters =>
      selectedStatus != null ||
      selectedCategory != null ||
      searchQuery.trim().isNotEmpty;

  Future<void> _openCategorySheet(BuildContext context) async {
    final result = await showModalBottomSheet<_CategorySheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (sheetContext) =>
          _CategoryFilterSheet(selectedCategory: selectedCategory),
    );
    if (result == null) return;
    onCategorySelected(result.category);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasCategory = selectedCategory != null;

    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: theme.dividerColor),
    );
    final focusedPillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            AppSpacing.xxs,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 12,
                    ),
                    border: pillBorder,
                    enabledBorder: pillBorder,
                    focusedBorder: focusedPillBorder,
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _openCategorySheet(context),
                  borderRadius: BorderRadius.circular(999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: hasCategory
                          ? (isDark
                                ? colorScheme.primary.withValues(alpha: 0.24)
                                : colorScheme.primary.withValues(alpha: 0.12))
                          : colorScheme.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: hasCategory
                            ? colorScheme.primary
                            : theme.dividerColor,
                        width: hasCategory ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasCategory
                              ? selectedCategory!.icon
                              : Icons.tune_rounded,
                          size: 18,
                          color: hasCategory
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xxs + 2),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 96),
                          child: Text(
                            hasCategory ? selectedCategory!.label : 'Kategori',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: hasCategory
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: hasCategory
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        StatusFilterBar(
          selectedStatus: selectedStatus,
          onSelected: onStatusSelected,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            0,
            AppSpacing.screenHorizontal,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _hasActiveFilters
                      ? 'Menampilkan $resultCount dari $totalCount laporan'
                      : 'Menampilkan $resultCount laporan',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (_hasActiveFilters)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                  ),
                  onPressed: () {
                    searchController.clear();
                    onResetFilters();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Reset Filter'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategorySheetResult {
  const _CategorySheetResult(this.category);

  final ReportCategory? category;
}

class _CategoryFilterSheet extends StatelessWidget {
  const _CategoryFilterSheet({required this.selectedCategory});

  final ReportCategory? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filter Kategori',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (selectedCategory != null)
                TextButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(const _CategorySheetResult(null)),
                  child: const Text('Reset'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _CategoryPillOption(
                label: 'Semua Kategori',
                icon: Icons.apps_rounded,
                selected: selectedCategory == null,
                onTap: () =>
                    Navigator.of(context).pop(const _CategorySheetResult(null)),
              ),
              for (final category in ReportCategory.values)
                _CategoryPillOption(
                  label: category.label,
                  icon: category.icon,
                  selected: selectedCategory == category,
                  onTap: () =>
                      Navigator.of(context).pop(_CategorySheetResult(category)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.onSurface,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _CategoryPillOption extends StatelessWidget {
  const _CategoryPillOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: selected
              ? (isDark
                    ? colorScheme.primary.withValues(alpha: 0.24)
                    : colorScheme.primary.withValues(alpha: 0.12))
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colorScheme.primary : theme.dividerColor,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xxs + 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: selected ? colorScheme.primary : colorScheme.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
