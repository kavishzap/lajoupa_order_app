import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/order_line_item_model.dart';

class OrderLineItemsList extends StatelessWidget {
  const OrderLineItemsList({super.key, required this.items});

  final List<OrderLineItemModel> items;

  String _money(double value) => CurrencyFormatter.format(value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${item.productName} × ${item.quantity}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    _money(item.computedLineTotal),
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              if (item.category.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(item.category, style: theme.textTheme.bodyMedium),
              ],
              if (item.specialInstructions.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Note: ${item.specialInstructions}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              if (item.addOns.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...item.addOns.map(
                  (addon) {
                    final totalQty = addon.quantity * item.quantity;
                    final totalPrice = addon.lineTotal * item.quantity;
                    return Padding(
                      padding: const EdgeInsets.only(left: 12, bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '＋ ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF8E8E93),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${addon.name} × $totalQty',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            _money(totalPrice),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
