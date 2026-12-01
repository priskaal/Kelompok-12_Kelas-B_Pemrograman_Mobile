import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/core/constants/app_spacing.dart';
import 'package:fixcampus/core/router/app_router.dart';
import 'package:fixcampus/core/widgets/role_shell.dart';
import 'package:fixcampus/core/widgets/state_views.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/report_card.dart';
import 'package:fixcampus/features/reports/widgets/report_search_filter_header.dart';

/// ADM-02: Admin All Reports screen with search and combined filters (Owner: Member 3).
class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final items = provider.filteredReports;
    final hasActiveFilters =
        provider.statusFilter != null ||
        provider.categoryFilter != null ||
        provider.searchQuery.trim().isNotEmpty;

    return RoleShell(
      currentIndex: 1,
      onDestinationSelected: (index) {
        if (index == 0) context.go(AppRoutes.adminHome);
        if (index == 2) context.go(AppRoutes.adminProfile);
      },
      appBar: AppBar(title: const Text('Kelola Laporan')),
      body: Column(
        children: [
          ReportSearchFilterHeader(
            searchController: _searchController,
            searchQuery: provider.searchQuery,
            searchHint: 'Cari judul, deskripsi, lokasi, kategori, pelapor...',
            onSearchChanged: provider.setSearchQuery,
            selectedStatus: provider.statusFilter,
            onStatusSelected: provider.setStatusFilter,
            selectedCategory: provider.categoryFilter,
            onCategorySelected: provider.setCategoryFilter,
            onResetFilters: provider.clearFilters,
            resultCount: items.length,
            totalCount: provider.totalCount,
          ),
          Expanded(
            child: provider.isLoading && provider.allReports.isEmpty
                ? const LoadingStateView(message: 'Memuat daftar laporan...')
                : provider.errorMessage != null && provider.allReports.isEmpty
                ? ErrorStateView(
                    message: provider.errorMessage!,
                    onRetry: provider.retryLoad,
                  )
                : items.isEmpty
                ? EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: hasActiveFilters
                        ? 'Tidak ada laporan yang sesuai.'
                        : 'Belum ada laporan',
                    message: hasActiveFilters
                        ? 'Coba ubah kata kunci atau reset filter yang aktif.'
                        : 'Laporan kerusakan fasilitas akan muncul di sini.',
                    actionLabel: hasActiveFilters ? 'Reset Filter' : null,
                    onAction: hasActiveFilters
                        ? () {
                            _searchController.clear();
                            provider.clearFilters();
                          }
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.xs,
                      AppSpacing.screenHorizontal,
                      AppSpacing.lg,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final report = items[index];
                      return ReportCard(
                        report: report,
                        showReporter: true,
                        onTap: () => context.push(
                          AppRoutes.adminReportDetail(report.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
