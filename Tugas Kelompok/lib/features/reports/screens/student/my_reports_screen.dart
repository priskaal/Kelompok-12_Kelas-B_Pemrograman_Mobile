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

/// STU-03: Reporter Reports screen with "Laporan Saya" and public "Laporan Kampus" tabs.
class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final _mySearchController = TextEditingController();
  final _campusSearchController = TextEditingController();

  @override
  void dispose() {
    _mySearchController.dispose();
    _campusSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();

    return DefaultTabController(
      length: 2,
      child: RoleShell(
        currentIndex: 1,
        onDestinationSelected: (index) {
          if (index == 0) context.go(AppRoutes.studentHome);
          if (index == 2) context.go(AppRoutes.studentProfile);
        },
        appBar: AppBar(
          title: const Text('Laporan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Laporan Saya'),
              Tab(text: 'Laporan Kampus'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Buat Laporan',
          onPressed: () => context.push(AppRoutes.studentReportNew),
          child: const Icon(Icons.add_rounded, size: 28),
        ),
        body: TabBarView(
          children: [
            _MyReportsTab(
              provider: provider,
              searchController: _mySearchController,
            ),
            _CampusReportsTab(
              provider: provider,
              searchController: _campusSearchController,
            ),
          ],
        ),
      ),
    );
  }
}

class _MyReportsTab extends StatelessWidget {
  const _MyReportsTab({required this.provider, required this.searchController});

  final ReportProvider provider;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    final items = provider.filteredReports;
    final hasFilter =
        provider.statusFilter != null ||
        provider.categoryFilter != null ||
        provider.searchQuery.trim().isNotEmpty;

    return Column(
      children: [
        ReportSearchFilterHeader(
          searchController: searchController,
          searchQuery: provider.searchQuery,
          searchHint: 'Cari judul, deskripsi, lokasi, kategori...',
          onSearchChanged: provider.setSearchQuery,
          selectedStatus: provider.statusFilter,
          onStatusSelected: provider.setStatusFilter,
          selectedCategory: provider.categoryFilter,
          onCategorySelected: provider.setCategoryFilter,
          onResetFilters: provider.clearFilters,
          resultCount: items.length,
          totalCount: provider.allReports.length,
        ),
        Expanded(
          child: provider.isLoading && provider.allReports.isEmpty
              ? const LoadingStateView(message: 'Memuat laporan Anda...')
              : provider.errorMessage != null && provider.allReports.isEmpty
              ? ErrorStateView(
                  message: provider.errorMessage!,
                  onRetry: provider.retryLoad,
                )
              : items.isEmpty
              ? EmptyStateView(
                  icon: hasFilter
                      ? Icons.search_off_rounded
                      : Icons.assignment_outlined,
                  title: hasFilter
                      ? 'Tidak ada laporan yang sesuai.'
                      : 'Belum ada laporan',
                  message: hasFilter
                      ? 'Coba ubah kata kunci pencarian atau reset filter yang aktif.'
                      : 'Anda belum pernah mengirim laporan kerusakan fasilitas.',
                  actionLabel: hasFilter ? 'Reset Filter' : 'Buat Laporan',
                  onAction: hasFilter
                      ? () {
                          searchController.clear();
                          provider.clearFilters();
                        }
                      : () => context.push(AppRoutes.studentReportNew),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    88,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final report = items[index];
                    return ReportCard(
                      report: report,
                      onTap: () => context.push(
                        AppRoutes.studentReportDetail(report.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CampusReportsTab extends StatelessWidget {
  const _CampusReportsTab({
    required this.provider,
    required this.searchController,
  });

  final ReportProvider provider;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    final items = provider.filteredCampusReports;
    final hasFilter =
        provider.campusStatusFilter != null ||
        provider.campusCategoryFilter != null ||
        provider.campusSearchQuery.trim().isNotEmpty;

    return Column(
      children: [
        ReportSearchFilterHeader(
          searchController: searchController,
          searchQuery: provider.campusSearchQuery,
          searchHint: 'Cari laporan kampus (judul, deskripsi, lokasi)...',
          onSearchChanged: provider.setCampusSearchQuery,
          selectedStatus: provider.campusStatusFilter,
          onStatusSelected: provider.setCampusStatusFilter,
          selectedCategory: provider.campusCategoryFilter,
          onCategorySelected: provider.setCampusCategoryFilter,
          onResetFilters: provider.clearCampusFilters,
          resultCount: items.length,
          totalCount: provider.campusReports.length,
        ),
        Expanded(
          child: provider.isCampusLoading && provider.campusReports.isEmpty
              ? const LoadingStateView(message: 'Memuat laporan kampus...')
              : provider.campusErrorMessage != null &&
                    provider.campusReports.isEmpty
              ? ErrorStateView(
                  message: provider.campusErrorMessage!,
                  onRetry: provider.retryLoad,
                )
              : items.isEmpty
              ? EmptyStateView(
                  icon: hasFilter
                      ? Icons.search_off_rounded
                      : Icons.apartment_outlined,
                  title: hasFilter
                      ? 'Tidak ada laporan yang sesuai.'
                      : 'Belum ada laporan kampus',
                  message: hasFilter
                      ? 'Coba ubah kata kunci atau reset filter yang aktif.'
                      : 'Semua laporan kerusakan fasilitas kampus akan tampil di sini.',
                  actionLabel: hasFilter ? 'Reset Filter' : null,
                  onAction: hasFilter
                      ? () {
                          searchController.clear();
                          provider.clearCampusFilters();
                        }
                      : null,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.xs,
                    AppSpacing.screenHorizontal,
                    88,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final report = items[index];
                    return ReportCard(
                      report: report,
                      // Keep reporter identity private in public campus feed.
                      showReporter: false,
                      onTap: () => context.push(
                        AppRoutes.studentReportDetail(report.id),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
