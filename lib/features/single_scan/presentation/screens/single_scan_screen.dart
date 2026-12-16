import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/app_button.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/core/widgets/connection_status_chip.dart';
import 'package:daya_light/core/widgets/product_card.dart';
import 'package:daya_light/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_state.dart';
import 'package:daya_light/features/single_scan/presentation/cubit/single_scan_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SingleScanScreen extends StatefulWidget {
  const SingleScanScreen({super.key});

  @override
  State<SingleScanScreen> createState() => _SingleScanScreenState();
}

class _SingleScanScreenState extends State<SingleScanScreen> {
  late final SingleScanCubit _cubit;
  final _manualController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final location = context.read<AuthCubit>().currentUser?.location;
    _cubit = sl<SingleScanCubit>()..attachTriggerListener(location);
  }

  @override
  void dispose() {
    _manualController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _showManualDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter EPC Manually'),
        content: TextField(
          controller: _manualController,
          decoration: const InputDecoration(
            labelText: 'EPC Hex Code',
            hintText: 'E28011700000020F1A2B0001',
          ),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final epc = _manualController.text.trim();
              Navigator.pop(ctx);
              _manualController.clear();
              if (epc.isNotEmpty) {
                final location =
                    context.read<AuthCubit>().currentUser?.location;
                _cubit.processManualOrReadEpc(epc, location: location);
              }
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            child: const Text('Scan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userLocation = context.read<AuthCubit>().currentUser?.location;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Scan Item'),
          actions: [
            IconButton(
              icon: const Icon(Icons.keyboard_outlined),
              tooltip: 'Manual EPC',
              onPressed: _showManualDialog,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Clear List',
              onPressed: _cubit.clearSession,
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      if (userLocation != null)
                        Text(
                          userLocation,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  BlocBuilder<SingleScanCubit, SingleScanState>(
                    builder: (context, state) {
                      return AppButton(
                        label: state.isScanning
                            ? 'Stop Scanning'
                            : 'Start Scanning',
                        icon: state.isScanning
                            ? Icons.stop_circle_outlined
                            : Icons.play_circle_outline_rounded,
                        backgroundColor: state.isScanning
                            ? AppColors.error
                            : AppColors.primary,
                        onPressed: state.isScanning
                            ? _cubit.stopScanning
                            : () => _cubit.startScanning(location: userLocation),
                      );
                    },
                  ),
                  BlocBuilder<SingleScanCubit, SingleScanState>(
                    builder: (context, state) {
                      if (state.isProcessing) {
                        return const Padding(
                          padding: EdgeInsets.only(top: AppSpacing.sm),
                          child: LinearProgressIndicator(),
                        );
                      }
                      if (state.errorMessage != null) {
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: BlocBuilder<SingleScanCubit, SingleScanState>(
                builder: (context, state) {
                  if (state.results.isEmpty) {
                    return AppEmptyView(
                      icon: Icons.sensors_rounded,
                      title: state.isScanning
                          ? 'Listening for RFID tags...'
                          : 'Ready to scan',
                      message: state.isScanning
                          ? 'Point the reader at a tagged item or press the handle trigger.'
                          : 'Tap Start Scanning or pull the handle trigger to identify items.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: state.results.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final entry = state.results[index];
                      final item = entry.item;
                      if (item == null) return const SizedBox.shrink();
                      return ProductCard(
                        item: item,
                        scanCategory: entry.category,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
