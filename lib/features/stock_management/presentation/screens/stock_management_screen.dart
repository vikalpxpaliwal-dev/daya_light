import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/app_button.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/core/widgets/product_card.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/stock_management/presentation/cubit/stock_management_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  late final StockManagementCubit _cubit;
  final _epcController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = sl<StockManagementCubit>();
  }

  @override
  void dispose() {
    _epcController.dispose();
    _notesController.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _confirmAndUpdate(
    InventoryItemEntity item,
    String targetStatus,
    String actionLabel,
  ) async {
    _notesController.clear();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm $actionLabel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('Change status to $targetStatus?'),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Reason or recipient',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 42),
              backgroundColor: targetStatus == 'MISSING'
                  ? AppColors.error
                  : AppColors.primary,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final location = context.read<AuthCubit>().currentUser?.location;
      await _cubit.updateStatus(
        epc: item.epc,
        status: targetStatus,
        location: location,
        notes: _notesController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canUpdate =
        context.read<AuthCubit>().currentUser?.canUpdateStatus ?? false;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Manage Stock')),
        body: !canUpdate
            ? const AppEmptyView(
                icon: Icons.lock_outline_rounded,
                title: 'Permission Required',
                message:
                    'Your account does not have UPDATE_STATUS permission to change item status.',
              )
            : BlocConsumer<StockManagementCubit, StockManagementState>(
                listener: (context, state) {
                  if (state.message != null &&
                      (state.phase == StockPhase.success ||
                          state.phase == StockPhase.queuedOffline ||
                          state.phase == StockPhase.failure)) {
                    final bg = state.phase == StockPhase.success
                        ? AppColors.success
                        : (state.phase == StockPhase.queuedOffline
                            ? AppColors.warning
                            : AppColors.error);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message!),
                        backgroundColor: bg,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _epcController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: InputDecoration(
                                  labelText: 'Scan or Enter EPC',
                                  hintText: 'E28011700000020F1A2B0001',
                                  prefixIcon: const Icon(Icons.nfc_rounded),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.search_rounded),
                                    onPressed: () {
                                      FocusScope.of(context).unfocus();
                                      _cubit.lookupEpc(_epcController.text);
                                    },
                                  ),
                                ),
                                onSubmitted: _cubit.lookupEpc,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppButton(
                                label: state.isListeningForTag
                                    ? 'Stop Reading Tag'
                                    : 'Read Tag with Reader',
                                icon: state.isListeningForTag
                                    ? Icons.stop_circle_outlined
                                    : Icons.sensors_rounded,
                                backgroundColor: state.isListeningForTag
                                    ? AppColors.error
                                    : AppColors.secondary,
                                onPressed: state.isListeningForTag
                                    ? _cubit.stopTagScan
                                    : _cubit.startTagScan,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (state.phase == StockPhase.lookingUp)
                        const AppLoadingView(message: 'Looking up item...')
                      else if (state.phase == StockPhase.updating)
                        const AppLoadingView(message: 'Updating item status...')
                      else if (state.item != null) ...[
                        ProductCard(item: state.item!),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Update Item Status',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: 'Check In (In Stock)',
                          icon: Icons.login_rounded,
                          backgroundColor: AppColors.success,
                          onPressed: () => _confirmAndUpdate(
                            state.item!,
                            'IN',
                            'Check In',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: 'Check Out',
                          icon: Icons.outbox_rounded,
                          backgroundColor: AppColors.info,
                          onPressed: () => _confirmAndUpdate(
                            state.item!,
                            'OUT',
                            'Check Out',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: 'Mark Missing',
                          icon: Icons.warning_amber_rounded,
                          backgroundColor: AppColors.error,
                          onPressed: () => _confirmAndUpdate(
                            state.item!,
                            'MISSING',
                            'Mark Missing',
                          ),
                        ),
                      ] else
                        const AppEmptyView(
                          icon: Icons.swap_horiz_rounded,
                          title: 'Scan an item to manage stock',
                          message:
                              'Read a tag with the UHR2 reader or enter an EPC to check in, check out, or mark an item missing.',
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
