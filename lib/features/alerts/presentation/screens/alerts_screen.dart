import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AlertsCubit>().loadAlerts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Missing Item Alerts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<AlertsCubit>().loadAlerts(),
          ),
        ],
      ),
      body: BlocBuilder<AlertsCubit, AlertsState>(
        builder: (context, state) {
          if (state.isLoading && state.alerts.isEmpty) {
            return const AppLoadingView(message: 'Loading alerts...');
          }
          if (state.errorMessage != null && state.alerts.isEmpty) {
            return AppErrorView(
              message: state.errorMessage!,
              onRetry: () => context.read<AlertsCubit>().loadAlerts(),
            );
          }
          if (state.alerts.isEmpty) {
            return const AppEmptyView(
              icon: Icons.check_circle_outline_rounded,
              title: 'No missing item alerts',
              message: 'New MISSING_DETECTED alerts will appear here.',
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<AlertsCubit>().loadAlerts(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: state.alerts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final alert = state.alerts[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.errorLight,
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.error,
                      ),
                    ),
                    title: Text(
                      alert.notes ?? 'Missing item detected',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (alert.location != null) Text(alert.location!),
                        Text(
                          LocalDateTimeUtils.formatDisplay(alert.createdAt),
                        ),
                        if (alert.epc != null && alert.epc!.isNotEmpty)
                          Text(
                            alert.epc!,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11.5,
                              color: AppColors.textTertiary,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
