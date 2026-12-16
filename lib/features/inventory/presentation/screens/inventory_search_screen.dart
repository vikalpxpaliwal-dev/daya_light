import 'package:daya_light/core/di/service_locator.dart';
import 'package:daya_light/core/theme/app_colors.dart';
import 'package:daya_light/core/theme/app_spacing.dart';
import 'package:daya_light/core/widgets/app_state_widgets.dart';
import 'package:daya_light/core/widgets/product_card.dart';
import 'package:daya_light/features/inventory/presentation/cubit/inventory_search_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InventorySearchScreen extends StatefulWidget {
  const InventorySearchScreen({super.key});

  @override
  State<InventorySearchScreen> createState() => _InventorySearchScreenState();
}

class _InventorySearchScreenState extends State<InventorySearchScreen> {
  late final InventorySearchCubit _cubit;
  final _queryController = TextEditingController();
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _cubit = sl<InventorySearchCubit>()..search();
  }

  @override
  void dispose() {
    _queryController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _runSearch() {
    FocusScope.of(context).unfocus();
    _cubit.search(
      query: _queryController.text,
      status: _selectedStatus,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Inventory')),
        body: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  TextField(
                    controller: _queryController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _runSearch(),
                    decoration: InputDecoration(
                      labelText: 'Search product, model, EPC, rack...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded),
                        onPressed: _runSearch,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _StatusChip(
                          label: 'All',
                          selected: _selectedStatus == null,
                          onTap: () {
                            setState(() => _selectedStatus = null);
                            _runSearch();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: 'In Stock',
                          selected: _selectedStatus == 'IN',
                          onTap: () {
                            setState(() => _selectedStatus = 'IN');
                            _runSearch();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: 'Checked Out',
                          selected: _selectedStatus == 'OUT',
                          onTap: () {
                            setState(() => _selectedStatus = 'OUT');
                            _runSearch();
                          },
                        ),
                        const SizedBox(width: 8),
                        _StatusChip(
                          label: 'Missing',
                          selected: _selectedStatus == 'MISSING',
                          onTap: () {
                            setState(() => _selectedStatus = 'MISSING');
                            _runSearch();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: BlocBuilder<InventorySearchCubit, InventorySearchState>(
                builder: (context, state) {
                  if (state is InventorySearchLoading) {
                    return const AppLoadingView(message: 'Searching stock...');
                  }
                  if (state is InventorySearchError) {
                    return AppErrorView(
                      message: state.message,
                      onRetry: _runSearch,
                    );
                  }
                  if (state is InventorySearchEmpty) {
                    return const AppEmptyView(
                      title: 'No matching items',
                      message: 'Try a different search term or status filter.',
                    );
                  }
                  if (state is InventorySearchLoaded) {
                    return RefreshIndicator(
                      onRefresh: () async => _runSearch(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: state.items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) =>
                            ProductCard(item: state.items[index]),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
