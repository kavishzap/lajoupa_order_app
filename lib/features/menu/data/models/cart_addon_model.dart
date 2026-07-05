import 'package:equatable/equatable.dart';

class CartAddOn extends Equatable {
  const CartAddOn({
    required this.productId,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.manufacturingPrice,
  });

  final String productId;
  final String name;
  final double price;
  final int quantity;
  final double? manufacturingPrice;

  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name': name,
        'price': price,
        'quantity': quantity,
        if (manufacturingPrice != null)
          'manufacturing_price': manufacturingPrice,
      };

  @override
  List<Object?> get props => [productId, name, price, quantity, manufacturingPrice];
}
