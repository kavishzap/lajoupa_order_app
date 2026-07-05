import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../order/data/repositories/order_repository.dart';
import '../bloc/cart_cubit.dart';
import '../widgets/cart_line_item.dart';
import '../widgets/menu_empty_state.dart';
import '../widgets/order_confirmed_dialog.dart';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    required this.orderRepository,
  });

  final OrderRepository orderRepository;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late final TextEditingController _tableController;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final cartState = context.read<CartCubit>().state;
    _tableController = TextEditingController(text: cartState.tableNumber);
    _nameController = TextEditingController(text: cartState.customerName);
  }

  @override
  void dispose() {
    _tableController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Review Order'),
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return MenuEmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add items from the menu to start an order.',
              actionLabel: 'Back to Menu',
              onAction: () => context.pop(),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    Text(
                      'Order Details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _tableController,
                      onChanged: context.read<CartCubit>().updateTableNumber,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Table Number *',
                        hintText: 'e.g. 12',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      onChanged: context.read<CartCubit>().updateCustomerName,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Name *',
                        hintText: 'Customer name',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Items',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(state.items.length, (index) {
                      final item = state.items[index];
                      return CartLineItem(
                        item: item,
                        index: index,
                        onRemove: () =>
                            context.read<CartCubit>().removeItem(index),
                        onQuantityChanged: (qty) => context
                            .read<CartCubit>()
                            .updateQuantity(index, qty),
                      );
                    }),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Subtotal',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          CurrencyFormatter.format(state.subtotal),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    if (state.submitError != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        state.submitError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: AppButton(
                    label: 'Confirm Order',
                    isLoading: state.isSubmitting,
                    isEnabled: state.canSubmit,
                    onPressed: () => _confirmOrder(context, state),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmOrder(BuildContext context, CartState state) async {
    final cartCubit = context.read<CartCubit>();
    cartCubit.setSubmitting(true);
    cartCubit.setSubmitError(null);

    try {
      final orderNumber = await widget.orderRepository.createOrder(
        items: state.items,
        table: state.tableNumber.trim(),
        reference: state.customerName.trim(),
      );

      if (!context.mounted) return;

      cartCubit.clearCart();

      await showOrderConfirmedDialog(
        context: context,
        orderNumber: orderNumber,
      );

      if (!context.mounted) return;
      context.goToHome();
    } catch (_) {
      cartCubit.setSubmitError(
        'Could not place order. Please try again.',
      );
    } finally {
      cartCubit.setSubmitting(false);
    }
  }
}
