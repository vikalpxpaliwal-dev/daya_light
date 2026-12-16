import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/core/widgets/status_badge.dart';
import 'package:daya_light/features/reports/data/reports_repository.dart';
import 'package:material_ui/material_ui.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({
    super.key,
    required this.type,
    required this.reportId,
  });

  final String type;
  final int reportId;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  ScanReportDetailEntity? _detail;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await sl<ReportsRepository>().getReportDetail(
        type: widget.type,
        id: widget.reportId,
      );
      if (mounted) {
        setState(() {
          _detail = detail;
          _loading = false;
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Unable to load report details.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Report #${widget.reportId}')),
      body: _loading
          ? const AppLoadingView(message: 'Loading report details...')
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : _detail == null
                  ? const AppEmptyView(
                      title: 'Report not found',
                      message: 'No details available for this report.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _detail!.report.location ?? 'Warehouse Scan',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'By ${_detail!.report.performedBy ?? 'Unknown'}',
                                ),
                                Text(
                                  LocalDateTimeUtils.formatDisplay(
                                    _detail!.report.scannedAt ??
                                        _detail!.report.createdAt,
                                  ),
                                ),
                                if (_detail!.report.durationSeconds != null)
                                  Text(
                                    'Duration: ${LocalDateTimeUtils.formatDuration(_detail!.report.durationSeconds)}',
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Items (${_detail!.items.length})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (_detail!.items.isEmpty)
                          const AppEmptyView(
                            title: 'No registered items',
                            message: 'This report has no recognized items.',
                          )
                        else
                          ..._detail!.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: Card(
                                child: ListTile(
                                  title: Text(
                                    item.productName ?? 'Unnamed Product',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (item.itemLocation != null)
                                        Text(item.itemLocation!),
                                      Text(
                                        item.epc,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 11.5,
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: StatusBadge.fromScanCategory(
                                    item.category,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
