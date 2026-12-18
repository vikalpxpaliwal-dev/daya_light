import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/routing/app_routes.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_radius.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/connection_status_chip.dart';
import 'package:daya_light/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_state.dart';
import 'package:daya_light/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_state.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/offline_sync_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardCubit _dashboardCubit;

  @override
  void initState() {
    super.initState();
    _dashboardCubit = sl<DashboardCubit>()..load();
    context.read<AlertsCubit>().startPolling();
  }

  @override
  void dispose() {
    _dashboardCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider.value(
      value: _dashboardCubit,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _DashboardHeader(
                onSearchTap: () => context.push(AppRoutes.inventory),
                onSettingsTap: () => context.push(AppRoutes.settings),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _dashboardCubit.load,
                  child: BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, authState) {
                      final user = authState is AuthAuthenticated
                          ? authState.user
                          : null;

                      return ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          // Welcome header
                          Card(
                            color: AppColors.primary,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back,',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user?.displayName ?? 'Operator',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.warehouse_outlined,
                                        size: 16,
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        user?.isAdmin == true
                                            ? 'All Locations (Admin)'
                                            : (user?.location ??
                                                  'Assigned Warehouse'),
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.95,
                                          ),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Status chips
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              BlocBuilder<RfidCubit, RfidState>(
                                builder: (context, rfidState) {
                                  return ConnectionStatusChip(
                                    icon: Icons.nfc_rounded,
                                    label: rfidState.status.label,
                                    isActive: rfidState.isConnected,
                                    onTap: () => rfidState.isConnected
                                        ? context.read<RfidCubit>().disconnect()
                                        : context.read<RfidCubit>().connect(),
                                  );
                                },
                              ),
                              BlocBuilder<OfflineSyncCubit, OfflineSyncState>(
                                builder: (context, syncState) {
                                  return ConnectionStatusChip(
                                    icon: syncState.isOnline
                                        ? Icons.wifi_rounded
                                        : Icons.wifi_off_rounded,
                                    label: syncState.isOnline
                                        ? 'Online'
                                        : 'Offline',
                                    isActive: syncState.isOnline,
                                    inactiveColor: AppColors.error,
                                    inactiveBg: AppColors.errorLight,
                                  );
                                },
                              ),
                            ],
                          ),

                          // Offline queue banner
                          BlocBuilder<OfflineSyncCubit, OfflineSyncState>(
                            builder: (context, syncState) {
                              if (syncState.pendingCount == 0) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.md,
                                ),
                                child: Card(
                                  color: AppColors.warningLight,
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.cloud_upload_outlined,
                                      color: AppColors.warning,
                                    ),
                                    title: Text(
                                      '${syncState.pendingCount} pending offline update(s)',
                                      style: const TextStyle(
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: const Text(
                                      'Tap to sync now when connected.',
                                    ),
                                    trailing:
                                        syncState.status ==
                                            OfflineSyncStatus.syncing
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.chevron_right_rounded,
                                          ),
                                    onTap:
                                        syncState.status ==
                                            OfflineSyncStatus.syncing
                                        ? null
                                        : () => context
                                              .read<OfflineSyncCubit>()
                                              .syncNow(),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Optional Dashboard Summary Metrics (shown only when API returns data)
                          BlocBuilder<DashboardCubit, DashboardState>(
                            builder: (context, dashState) {
                              if (dashState is! DashboardLoaded) {
                                return const SizedBox.shrink();
                              }
                              final s = dashState.summary;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.lg,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _MetricTile(
                                        label: 'Total',
                                        value: s.totalAssets.toString(),
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: _MetricTile(
                                        label: 'In Stock',
                                        value: s.inCount.toString(),
                                        color: AppColors.success,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: _MetricTile(
                                        label: 'Out',
                                        value: s.outCount.toString(),
                                        color: AppColors.info,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: _MetricTile(
                                        label: 'Missing',
                                        value: s.missingCount.toString(),
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: AppSpacing.xl),
                          Text('Quick Actions', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.md),

                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: 1.08,
                            children: [
                              _ActionCard(
                                title: 'Scan Item',
                                subtitle: 'Single RFID scan',
                                icon: Icons.sensors_rounded,
                                color: AppColors.primary,
                                enabled: user?.canScanRead ?? true,
                                onTap: () => context.push(AppRoutes.singleScan),
                              ),
                              _ActionCard(
                                title: 'Verify Warehouse',
                                subtitle: 'Bulk stock count',
                                icon: Icons.fact_check_outlined,
                                color: AppColors.secondary,
                                enabled: user?.canUpdateStatus ?? false,
                                onTap: () =>
                                    context.push(AppRoutes.bulkVerification),
                              ),
                              _ActionCard(
                                title: 'Manage Stock',
                                subtitle: 'Check in / out',
                                icon: Icons.swap_horiz_rounded,
                                color: AppColors.info,
                                enabled: user?.canUpdateStatus ?? false,
                                onTap: () =>
                                    context.push(AppRoutes.stockManagement),
                              ),
                              _ActionCard(
                                title: 'Scan History',
                                subtitle: 'Single & bulk logs',
                                icon: Icons.history_rounded,
                                color: const Color(0xFF4F46E5),
                                enabled: user?.canScanRead ?? true,
                                onTap: () => context.push(AppRoutes.reports),
                              ),
                              _ActionCard(
                                title: 'Alerts',
                                subtitle: 'Missing item alerts',
                                icon: Icons.notifications_active_outlined,
                                color: AppColors.warning,
                                enabled: true,
                                onTap: () => context.push(AppRoutes.alerts),
                              ),
                              _ActionCard(
                                title: 'Settings',
                                subtitle: 'Server & reader',
                                icon: Icons.settings_outlined,
                                color: AppColors.textSecondary,
                                enabled: true,
                                onTap: () => context.push(AppRoutes.settings),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: () => context.push(AppRoutes.inventory),
                            icon: const Icon(Icons.inventory_2_outlined),
                            label: const Text('Browse & Search Inventory'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.onSettingsTap,
    required this.onSearchTap,
  });

  final VoidCallback onSettingsTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Image.asset(
                'assets/images/virtualsphere_logo.png',
                height: 34,
                fit: BoxFit.contain,
                alignment: Alignment.bottomLeft,
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomRight,
                  child: Text(
                    'Daya Light',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                      letterSpacing: -0.6,
                      height: 0.95,
                    ),
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _HeaderIconButton(
                icon: Icons.settings_outlined,
                tooltip: 'Settings',
                onTap: onSettingsTap,
              ),
              const SizedBox(width: AppSpacing.sm),
              _HeaderIconButton(
                icon: Icons.search_rounded,
                tooltip: 'Search Inventory',
                onTap: onSearchTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 19, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled
              ? onTap
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'You do not have permission for this action.',
                      ),
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
