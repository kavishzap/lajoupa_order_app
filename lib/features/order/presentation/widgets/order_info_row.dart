import 'package:flutter/material.dart';

import 'order_display_styles.dart';

class OrderInfoRow extends StatelessWidget {
  const OrderInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 64,
          child: Text(label, style: OrderDisplayStyles.bodySecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: OrderDisplayStyles.bodyColored(
              valueColor ?? OrderDisplayStyles.body.color!,
            ),
          ),
        ),
      ],
    );
  }
}
