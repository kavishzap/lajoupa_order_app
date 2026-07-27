import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/models/order_model.dart';
import 'order_display_styles.dart';
import 'order_info_row.dart';
import 'order_line_items_list.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onPrint,
    this.onDelete,
  });

  final OrderModel order;
  final VoidCallback onPrint;
  final VoidCallback? onDelete;

  String _formatDateTime(DateTime? value) {
    if (value == null) return '—';
    final local = value.toLocal();
    final hour = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
    final period = local.hour >= 12 ? 'PM' : 'AM';
    final minute = local.minute.toString().padLeft(2, '0');
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year} • $hour:$minute $period';
  }

  String _money(double value) => CurrencyFormatter.format(value);

  @override
  Widget build(BuildContext context) {
    final isCompleted = order.status;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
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
                    Text(order.orderNumber, style: OrderDisplayStyles.headline),
                    const SizedBox(height: 6),
                    Text(
                      _formatDateTime(order.createdAt),
                      style: OrderDisplayStyles.bodySecondary,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.successSoft : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isCompleted ? 'Completed' : 'Pending',
                  style: OrderDisplayStyles.badge.copyWith(
                    color: isCompleted ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OrderInfoRow(label: 'Table', value: order.table),
          const SizedBox(height: 8),
          OrderInfoRow(label: 'Name', value: order.reference),
          const SizedBox(height: 8),
          OrderInfoRow(
            label: 'Total',
            value: _money(order.orderTotal),
            valueColor: AppColors.accent,
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 18),
          const Text('Items', style: OrderDisplayStyles.body),
          const SizedBox(height: 14),
          OrderLineItemsList(items: order.items),
          const SizedBox(height: 12),
          AppButton(
            label: 'Print',
            icon: Icons.print_outlined,
            variant: AppButtonVariant.outline,
            height: 48,
            onPressed: onPrint,
          ),
          if (!isCompleted && onDelete != null) ...[
            const SizedBox(height: 10),
            AppButton(
              label: 'Delete',
              icon: Icons.delete_outline_rounded,
              variant: AppButtonVariant.danger,
              height: 48,
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}
