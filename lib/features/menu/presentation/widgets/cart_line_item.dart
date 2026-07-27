import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../bloc/cart_cubit.dart';
import '../widgets/quantity_selector.dart';

class CartLineItem extends StatelessWidget {
  const CartLineItem({
    super.key,
    required this.item,
    required this.index,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  final CartItem item;
  final int index;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;

  String _formatPrice(double price) => CurrencyFormatter.format(price);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.productName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(item.category, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
            ],
          ),
          if (item.specialInstructions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Note: ${item.specialInstructions}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
          if (item.addOns.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Add-ons', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            ...item.addOns.map(
              (addon) {
                final totalQty = addon.quantity * item.quantity;
                final totalPrice = addon.lineTotal * item.quantity;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${addon.name} x$totalQty (${_formatPrice(totalPrice)})',
                    style: theme.textTheme.bodyMedium,
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              QuantitySelector(
                quantity: item.quantity,
                onDecrement: () => onQuantityChanged(item.quantity - 1),
                onIncrement: () => onQuantityChanged(item.quantity + 1),
              ),
              const Spacer(),
              Text(
                _formatPrice(item.lineTotal),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
