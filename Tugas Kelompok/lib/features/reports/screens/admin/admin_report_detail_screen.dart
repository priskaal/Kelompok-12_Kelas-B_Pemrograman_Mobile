import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixcampus/features/reports/providers/report_provider.dart';
import 'package:fixcampus/features/reports/widgets/status_update_sheet.dart';
import 'package:fixcampus/features/reports/screens/shared/report_detail_screen.dart';

/// ADM-03: Admin Report Detail screen with status update sheet (Owner: Member 3).
class AdminReportDetailScreen extends StatelessWidget {
  const AdminReportDetailScreen({super.key, required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportProvider>().findById(reportId);

    return ReportDetailScreen(
      reportId: reportId,
      showReporter: true,
      bottomAction: report == null
          ? null
          : FilledButton.icon(
              onPressed: () async {
                final updated = await showStatusUpdateSheet(
                  context,
                  report: report,
                );
                if (updated && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Status laporan berhasil diperbarui.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Perbarui Status'),
            ),
    );
  }
}
