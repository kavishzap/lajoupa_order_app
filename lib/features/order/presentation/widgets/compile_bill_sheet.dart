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

class _CustomerOption {
  const _CustomerOption({
    required this.name,
    required this.table,
    required this.orderCount,
    required this.total,
  });

  final String name;
  final String table;
  final int orderCount;
  final double total;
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

  List<_CustomerOption> get _customers {
    final grouped = <String, _CustomerOption>{};

    for (final order in widget.orders) {
      final name = order.reference.trim();
      if (name.isEmpty) continue;

      final table = order.table.trim();
      final key = '${name.toLowerCase()}|$table';
      final existing = grouped[key];
      if (existing == null) {
        grouped[key] = _CustomerOption(
          name: name,
          table: table,
          orderCount: 1,
          total: order.orderTotal,
        );
      } else {
        grouped[key] = _CustomerOption(
          name: existing.name,
          table: existing.table,
          orderCount: existing.orderCount + 1,
          total: existing.total + order.orderTotal,
        );
      }
    }

    final customers = grouped.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return customers;
  }

  void _applyFilter() {
    final table = _tableController.text.trim().toLowerCase();
    final name = _nameController.text.trim().toLowerCase();

    if (table.isEmpty && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a table number or customer name to filter.'),
        ),
      );
      return;
    }

    setState(() {
      _hasFiltered = true;
      _lastFilterName = _nameController.text.trim();
      _filtered = widget.orders.where((order) {
        final tableMatch = table.isEmpty ||
            order.table.trim().toLowerCase() == table;
        final nameMatch = name.isEmpty ||
            order.reference.trim().toLowerCase() == name;
        return tableMatch && nameMatch;
      }).toList();
    });
  }

  void _selectCustomer(_CustomerOption customer) {
    _nameController.text = customer.name;
    _tableController.text = customer.table;
    _applyFilter();
  }

  Future<void> _showCustomers() async {
    final customers = _customers;
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No customer names found in the last 48 hours.'),
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        var query = '';

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.92,
              builder: (context, scrollController) {
                return StatefulBuilder(
                  builder: (context, setSheetState) {
                    final filtered = query.trim().isEmpty
                        ? customers
                        : customers.where((customer) {
                            final q = query.trim().toLowerCase();
                            return customer.name.toLowerCase().contains(q) ||
                                customer.table.toLowerCase().contains(q);
                          }).toList();

                    return Column(
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.borderStrong,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Customers',
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Last 48 hours • tap a name to compile their bill',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                          child: TextField(
                            autofocus: false,
                            textCapitalization: TextCapitalization.words,
                            onChanged: (value) {
                              setSheetState(() => query = value);
                            },
                            decoration: const InputDecoration(
                              labelText: 'Search',
                              hintText: 'Name or table',
                              prefixIcon: Icon(Icons.search_rounded),
                              isDense: true,
                            ),
                          ),
                        ),
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    'No customers match your search.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                )
                              : ListView.separated(
                                  controller: scrollController,
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 8, 12, 24),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 4),
                                  itemBuilder: (context, index) {
                                    final customer = filtered[index];
                                    return ListTile(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: AppColors.accentSoft,
                                        foregroundColor: AppColors.accent,
                                        child: Text(
                                          customer.name.isNotEmpty
                                              ? customer.name[0].toUpperCase()
                                              : '?',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        customer.name,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      subtitle: Text(
                                        customer.table.isEmpty
                                            ? '${customer.orderCount} order(s)'
                                            : 'Table ${customer.table} • ${customer.orderCount} order(s)',
                                      ),
                                      trailing: Text(
                                        CurrencyFormatter.format(customer.total),
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          color: AppColors.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onTap: () {
                                        Navigator.pop(sheetContext);
                                        _selectCustomer(customer);
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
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
                  'Filter by table and/or name, or pick a customer from the last 48 hours.',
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
                const SizedBox(height: 12),
                AppButton(
                  label: 'View Customers',
                  icon: Icons.people_outline_rounded,
                  variant: AppButtonVariant.outline,
                  height: 48,
                  onPressed: _showCustomers,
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
                          ? 'No orders found for this table in the last 48 hours.'
                          : 'No orders found for this filter in the last 48 hours.',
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
