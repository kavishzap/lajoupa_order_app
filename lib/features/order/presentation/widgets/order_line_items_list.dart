import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../data/models/order_line_item_model.dart';
import 'order_display_styles.dart';

class OrderLineItemsList extends StatelessWidget {
  const OrderLineItemsList({super.key, required this.items});

  final List<OrderLineItemModel> items;

  String _money(double value) => CurrencyFormatter.format(value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${item.productName} × ${item.quantity}',
                      style: OrderDisplayStyles.body,
                    ),
                  ),
                  Text(
                    _money(item.computedLineTotal),
                    style: OrderDisplayStyles.body,
                  ),
                ],
              ),
              if (item.category.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(item.category, style: OrderDisplayStyles.bodySecondary),
              ],
              if (item.specialInstructions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Note: ${item.specialInstructions}',
                  style: OrderDisplayStyles.body,
                ),
              ],
              if (item.addOns.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...item.addOns.map(
                  (addon) {
                    final totalQty = addon.quantity * item.quantity;
                    final totalPrice = addon.lineTotal * item.quantity;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('+ ', style: OrderDisplayStyles.body),
                          Expanded(
                            child: Text(
                              '${addon.name} × $totalQty',
                              style: OrderDisplayStyles.body,
                            ),
                          ),
                          Text(
                            _money(totalPrice),
                            style: OrderDisplayStyles.body,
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
