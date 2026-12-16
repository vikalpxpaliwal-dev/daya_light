import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/routing/app_routes.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/features/reports/data/reports_repository.dart';
import 'package:daya_light/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ReportsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<ReportsCubit>()..loadAll();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Scan History'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Single Scans'),
                Tab(text: 'Bulk Verifications'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: _cubit.loadAll,
              ),
            ],
          ),
          body: BlocBuilder<ReportsCubit, ReportsState>(
            builder: (context, state) {
              return TabBarView(
                children: [
                  _ReportList(
                    isLoading: state.isLoadingSingle,
                    error: state.singleError,
                    reports: state.singleReports,
                    type: 'SINGLE',
                    onRetry: _cubit.loadSingle,
                  ),
                  _ReportList(
                    isLoading: state.isLoadingBulk,
                    error: state.bulkError,
                    reports: state.bulkReports,
                    type: 'BULK',
                    onRetry: _cubit.loadBulk,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportList extends StatelessWidget {
  const _ReportList({
    required this.isLoading,
    required this.error,
    required this.reports,
    required this.type,
    required this.onRetry,
  });

  final bool isLoading;
  final String? error;
  final List<ScanReportSummaryEntity> reports;
  final String type;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const AppLoadingView(message: 'Loading history...');
    if (error != null) return AppErrorView(message: error!, onRetry: onRetry);
    if (reports.isEmpty) {
      return const AppEmptyView(
        title: 'No reports yet',
        message: 'Completed scans will appear here automatically.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final report = reports[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            leading: CircleAvatar(
              backgroundColor: type == 'BULK'
                  ? AppColors.secondaryLight
                  : AppColors.primaryLight,
              child: Icon(
                type == 'BULK'
                    ? Icons.fact_check_outlined
                    : Icons.sensors_rounded,
                color: type == 'BULK' ? AppColors.secondary : AppColors.primary,
              ),
            ),
            title: Text(
              report.location ?? 'Report #${report.id}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  '${report.performedBy ?? 'Unknown'} • ${LocalDateTimeUtils.formatDisplay(report.scannedAt ?? report.createdAt)}',
                ),
                const SizedBox(height: 4),
                Text(
                  type == 'BULK'
                      ? 'Found ${report.foundCount ?? 0}  •  Missing ${report.missingCount ?? 0}  •  Unexpected ${report.unexpectedCount ?? 0}'
                      : 'Detected ${report.totalDetected ?? 0}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(
              AppRoutes.reportDetail(type.toLowerCase(), report.id),
            ),
          ),
        );
      },
    );
  }
}
