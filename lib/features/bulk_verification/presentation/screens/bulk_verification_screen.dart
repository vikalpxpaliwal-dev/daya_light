import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/core/widgets/app_button.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/core/widgets/connection_status_chip.dart';
import 'package:daya_light/core/widgets/product_card.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/bulk_verification/presentation/cubit/bulk_verification_cubit.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BulkVerificationScreen extends StatefulWidget {
  const BulkVerificationScreen({super.key});

  @override
  State<BulkVerificationScreen> createState() => _BulkVerificationScreenState();
}

class _BulkVerificationScreenState extends State<BulkVerificationScreen> {
  late final BulkVerificationCubit _cubit;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().currentUser;
    _cubit = sl<BulkVerificationCubit>()
      ..loadLocations(
        isAdmin: user?.isAdmin ?? false,
        assignedLocation: user?.location,
      );
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().currentUser;
    final isAdmin = user?.isAdmin ?? false;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Verify Warehouse'),
          actions: [
            BlocBuilder<BulkVerificationCubit, BulkVerificationState>(
              builder: (context, state) {
                if (state.phase == BulkVerificationPhase.results) {
                  return IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'New Verification',
                    onPressed: _cubit.reset,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: BlocBuilder<BulkVerificationCubit, BulkVerificationState>(
          builder: (context, state) {
            if (state.phase == BulkVerificationPhase.loadingLocations) {
              return const AppLoadingView(message: 'Loading locations...');
            }

            if (state.phase == BulkVerificationPhase.submitting) {
              return const AppLoadingView(
                message: 'Comparing scanned tags with warehouse stock...',
              );
            }

            if (state.phase == BulkVerificationPhase.results &&
                state.result != null) {
              return _VerificationResultsView(result: state.result!);
            }

            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocBuilder<RfidCubit, RfidState>(
                    builder: (context, rfidState) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: ConnectionStatusChip(
                          icon: Icons.nfc_rounded,
                          label: rfidState.status.label,
                          isActive: rfidState.isConnected,
                          onTap: () => rfidState.isConnected
                              ? context.read<RfidCubit>().disconnect()
                              : context.read<RfidCubit>().connect(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (isAdmin && state.locations.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: state.selectedLocation,
                      decoration: const InputDecoration(
                        labelText: 'Warehouse Location',
                        prefixIcon: Icon(Icons.warehouse_outlined),
                      ),
                      items: state.locations
                          .map(
                            (loc) => DropdownMenuItem(
                              value: loc.name,
                              child: Text(loc.name),
                            ),
                          )
                          .toList(),
                      onChanged: state.phase == BulkVerificationPhase.scanning
                          ? null
                          : (val) {
                              if (val != null) _cubit.selectLocation(val);
                            },
                    )
                  else
                    Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.warehouse_outlined,
                          color: AppColors.primary,
                        ),
                        title: const Text('Location'),
                        subtitle: Text(
                          state.selectedLocation ?? 'Assigned Warehouse',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    color: state.phase == BulkVerificationPhase.scanning
                        ? AppColors.primaryLight
                        : AppColors.surface,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxl,
                        horizontal: AppSpacing.lg,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${state.collectedEpcs.length}',
                            style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Unique tags scanned',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Chip(
                            avatar: const Icon(Icons.timer_outlined, size: 18),
                            label: Text(
                              LocalDateTimeUtils.formatDuration(
                                state.elapsedSeconds,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      state.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Verification creates a report only. It does not change any item status.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (state.phase == BulkVerificationPhase.scanning)
                    AppButton(
                      label: 'Finish & Verify',
                      icon: Icons.check_circle_outline_rounded,
                      backgroundColor: AppColors.secondary,
                      onPressed: _cubit.finishAndSubmit,
                    )
                  else
                    AppButton(
                      label: 'Start Verification Scan',
                      icon: Icons.play_circle_outline_rounded,
                      onPressed: _cubit.startScanning,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VerificationResultsView extends StatelessWidget {
  const _VerificationResultsView({required this.result});

  final ScanVerifyResultEntity result;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Row(
                  children: [
                    _CountPill(
                      label: 'Expected',
                      count: result.totalExpected,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      label: 'Found',
                      count: result.totalFound,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      label: 'Missing',
                      count: result.totalMissing,
                      color: AppColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _CountPill(
                      label: 'Unexpected',
                      count: result.totalUnexpected,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      label: 'Unavailable',
                      count: result.totalUnavailable,
                      color: AppColors.info,
                    ),
                    const SizedBox(width: 8),
                    _CountPill(
                      label: 'Scanned',
                      count: result.totalScanned,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Material(
            color: AppColors.surface,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'FOUND'),
                Tab(text: 'MISSING'),
                Tab(text: 'UNEXPECTED'),
                Tab(text: 'UNAVAILABLE'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ItemListTab(
                  items: result.foundItems,
                  category: 'FOUND',
                  emptyMessage: 'No expected items were detected.',
                ),
                _ItemListTab(
                  items: result.missingItems,
                  category: 'MISSING',
                  emptyMessage: 'All expected items were accounted for.',
                ),
                _ItemListTab(
                  items: result.unexpectedItems,
                  category: 'UNEXPECTED',
                  emptyMessage: 'No items from other locations detected.',
                ),
                _ItemListTab(
                  items: result.unavailableItems,
                  category: 'UNAVAILABLE',
                  emptyMessage: 'No checked-out or missing items scanned.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemListTab extends StatelessWidget {
  const _ItemListTab({
    required this.items,
    required this.category,
    required this.emptyMessage,
  });

  final List<InventoryItemEntity> items;
  final String category;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppEmptyView(
        title: 'No $category items',
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => ProductCard(
        item: items[index],
        scanCategory: category,
      ),
    );
  }
}
