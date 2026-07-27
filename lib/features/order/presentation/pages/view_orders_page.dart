import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../core/printing/print_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../menu/presentation/widgets/menu_empty_state.dart';
import '../../../menu/presentation/widgets/menu_shimmer.dart';
import '../../data/models/order_model.dart';
import '../bloc/orders_cubit.dart';
import '../bloc/orders_state.dart';
import '../widgets/compile_bill_sheet.dart';
import '../widgets/order_card.dart';

class ViewOrdersPage extends StatefulWidget {
  const ViewOrdersPage({super.key});

  @override
  State<ViewOrdersPage> createState() => _ViewOrdersPageState();
}

class _ViewOrdersPageState extends State<ViewOrdersPage> {
  final _tableController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrders();
  }

  @override
  void dispose() {
    _tableController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _printOrder(OrderModel order) {
    printOrderReceipt(context, order);
  }

  Future<void> _confirmAndDelete(OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Delete order?'),
          content: Text(
            'Permanently delete ${order.orderNumber}? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final deleted =
        await context.read<OrdersCubit>().deletePendingOrder(order.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? '${order.orderNumber} deleted'
              : 'Could not delete ${order.orderNumber}. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('View Orders'),
        actions: [
          IconButton(
            onPressed: () => showPrinterSetup(context),
            icon: const Icon(Icons.print_outlined),
            tooltip: 'Printer setup',
          ),
          IconButton(
            onPressed: () => context.read<OrdersCubit>().loadOrders(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.status == OrdersStatus.loading) {
            return const MenuShimmer();
          }

          if (state.status == OrdersStatus.error) {
            return MenuEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load orders',
              message: state.errorMessage ?? 'Please try again.',
              actionLabel: 'Retry',
              onAction: () => context.read<OrdersCubit>().loadOrders(),
            );
          }

          final filteredOrders = state.filteredOrders;
          final ordersCubit = context.read<OrdersCubit>();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: AppButton(
                  label: 'Compile Bill',
                  icon: Icons.receipt_long_outlined,
                  variant: AppButtonVariant.outline,
                  height: 48,
                  isEnabled: state.orders.isNotEmpty,
                  onPressed: () => showCompileBillSheet(
                    context: context,
                    orders: state.orders,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tableController,
                        onChanged: ordersCubit.updateTableFilter,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Table',
                          hintText: 'e.g. 12',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        onChanged: ordersCubit.updateNameFilter,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          hintText: 'Customer name',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.hasActiveFilters)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        _tableController.clear();
                        _nameController.clear();
                        ordersCubit.clearFilters();
                      },
                      child: const Text('Clear filters'),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    state.hasActiveFilters
                        ? 'Showing ${filteredOrders.length} of ${state.orders.length} order(s)'
                        : 'Last 48 hours • ${state.orders.length} order(s)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              Expanded(
                child: state.orders.isEmpty
                    ? const MenuEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No orders yet',
                        message:
                            'Orders from the last 48 hours will appear here.',
                      )
                    : filteredOrders.isEmpty
                        ? MenuEmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No matching orders',
                            message:
                                'Try a different table number or customer name.',
                            actionLabel: 'Clear filters',
                            onAction: () {
                              _tableController.clear();
                              _nameController.clear();
                              ordersCubit.clearFilters();
                            },
                          )
                        : RefreshIndicator(
                            onRefresh: () =>
                                context.read<OrdersCubit>().loadOrders(),
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              itemCount: filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = filteredOrders[index];
                                return OrderCard(
                                  order: order,
                                  onPrint: () => _printOrder(order),
                                  onDelete: order.status
                                      ? null
                                      : () => _confirmAndDelete(order),
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}
