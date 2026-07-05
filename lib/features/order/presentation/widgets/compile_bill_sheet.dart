import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/printing/print_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/models/order_model.dart';
import 'order_line_items_list.dart';

Future<void> showCompileBillSheet({
  required BuildContext context,
  required List<OrderModel> orders,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => CompileBillSheet(orders: orders),
  );
}

class CompileBillSheet extends StatefulWidget {
  const CompileBillSheet({super.key, required this.orders});

  final List<OrderModel> orders;

  @override
  State<CompileBillSheet> createState() => _CompileBillSheetState();
}

class _CompileBillSheetState extends State<CompileBillSheet> {
  final _tableController = TextEditingController();
  final _nameController = TextEditingController();

  List<OrderModel> _filtered = [];
  bool _hasFiltered = false;
  String _lastFilterName = '';

  @override
  void dispose() {
    _tableController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final table = _tableController.text.trim().toLowerCase();
    final name = _nameController.text.trim().toLowerCase();

    if (table.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a table number to filter orders.')),
      );
      return;
    }

    setState(() {
      _hasFiltered = true;
      _lastFilterName = _nameController.text.trim();
      _filtered = widget.orders.where((order) {
        final tableMatch = order.table.trim().toLowerCase() == table;
        if (name.isEmpty) return tableMatch;
        return tableMatch && order.reference.trim().toLowerCase() == name;
      }).toList();
    });
  }

  double get _compiledTotal =>
      _filtered.fold(0.0, (sum, order) => sum + order.orderTotal);

  void _printCompiledBill() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter customer name to print the bill.')),
      );
      return;
    }

    printCompiledBillReceipt(
      context,
      orders: _filtered,
      table: _tableController.text.trim(),
      customerName: _nameController.text.trim(),
      total: _compiledTotal,
    );
  }

  String _money(double value) => CurrencyFormatter.format(value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Compile Bill', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Filter orders by table. Add a name to narrow results or before printing.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _tableController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Table Number',
                    hintText: 'e.g. 12',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  onChanged: (_) => setState(() {}),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'Customer name',
                    helperText: 'Optional for filter · required to print',
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Apply Filter',
                  height: 48,
                  onPressed: _applyFilter,
                ),
                if (_hasFiltered) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        'Compiled Orders (${_filtered.length})',
                        style: theme.textTheme.titleLarge,
                      ),
                      const Spacer(),
                      Text(
                        _money(_compiledTotal),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_filtered.isEmpty)
                    Text(
                      _lastFilterName.isEmpty
                          ? 'No orders found for this table in the last 24 hours.'
                          : 'No orders found for this table and name in the last 24 hours.',
                      style: theme.textTheme.bodyMedium,
                    )
                  else
                    ..._filtered.map(
                      (order) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: AppDecorations.card(radius: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderNumber,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    'Name',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    order.reference.trim().isEmpty
                                        ? '—'
                                        : order.reference.trim(),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _money(order.orderTotal),
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            OrderLineItemsList(items: order.items),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'Print',
                    icon: Icons.print_outlined,
                    variant: AppButtonVariant.outline,
                    isEnabled:
                        _filtered.isNotEmpty &&
                        _nameController.text.trim().isNotEmpty,
                    onPressed: _printCompiledBill,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
