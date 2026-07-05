import 'package:flutter/material.dart';

import '../../data/models/product_model.dart';
import '../widgets/addons_section.dart';
import '../widgets/add_to_cart_flow.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_selector.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';

Future<void> showProductDetailsSheet({
  required BuildContext context,
  required ProductModel product,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ProductDetailsSheet(product: product),
  );
}

class ProductDetailsSheet extends StatefulWidget {
  const ProductDetailsSheet({super.key, required this.product});

  final ProductModel product;

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  int _quantity = 1;
  final _instructionsController = TextEditingController();

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  String _formatPrice(double price) => CurrencyFormatter.format(price);

  Future<void> _addToCart() async {
    final product = widget.product;
    final instructions = _instructionsController.text.trim();
    final rootContext = context;

    Navigator.of(rootContext).pop();

    await handleAddToCartFlow(
      context: rootContext,
      product: product,
      quantity: _quantity,
      specialInstructions: instructions,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D1D6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AspectRatio(
                          aspectRatio: 1.4,
                          child: ProductImage(
                            image: product.productImage,
                            iconSize: 64,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        product.productName,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.productDescription ?? 'No description available.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'Price',
                        value: _formatPrice(product.productSellingPrice),
                      ),
                      _DetailRow(
                        label: 'Category',
                        value: product.productCategory ?? 'Uncategorized',
                      ),
                      _DetailRow(
                        label: 'Quantity Available',
                        value: '${product.productQty ?? 0}',
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Special Instructions',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _instructionsController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Add notes for the kitchen...',
                          filled: true,
                          fillColor: theme.colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                BorderSide(color: theme.colorScheme.outline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                BorderSide(color: theme.colorScheme.outline),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const AddOnsSection(),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Text('Quantity', style: theme.textTheme.titleMedium),
                          const Spacer(),
                          QuantitySelector(
                            quantity: _quantity,
                            onDecrement: () {
                              if (_quantity > 1) {
                                setState(() => _quantity--);
                              }
                            },
                            onIncrement: () => setState(() => _quantity++),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Add To Cart',
                        onPressed: _addToCart,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const Spacer(),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
