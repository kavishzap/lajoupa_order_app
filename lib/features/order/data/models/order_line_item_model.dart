import 'package:equatable/equatable.dart';

class OrderLineItemModel extends Equatable {
  const OrderLineItemModel({
    required this.productName,
    required this.price,
    required this.quantity,
    required this.category,
    this.specialInstructions = '',
    this.lineTotal,
    this.addOns = const [],
  });

  final String productName;
  final double price;
  final int quantity;
  final String category;
  final String specialInstructions;
  final double? lineTotal;
  final List<OrderAddOnLineModel> addOns;

  factory OrderLineItemModel.fromJson(Map<String, dynamic> json) {
    final addOnsRaw = json['add_ons'];
    final addOns = addOnsRaw is List
        ? addOnsRaw
            .map(
              (item) => OrderAddOnLineModel.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList()
        : <OrderAddOnLineModel>[];

    return OrderLineItemModel(
      productName: json['product_name'] as String? ?? 'Unknown item',
      price: _toDouble(json['price']),
      quantity: _toInt(json['quantity']) ?? 1,
      category: json['category'] as String? ?? '',
      specialInstructions: json['special_instructions'] as String? ?? '',
      lineTotal: json['line_total'] != null ? _toDouble(json['line_total']) : null,
      addOns: addOns,
    );
  }

  double get computedLineTotal {
    if (lineTotal != null) return lineTotal!;
    final addOnTotal = addOns.fold(0.0, (sum, addon) => sum + addon.lineTotal);
    return (price + addOnTotal) * quantity;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
        productName,
        price,
        quantity,
        category,
        specialInstructions,
        lineTotal,
        addOns,
      ];
}

class OrderAddOnLineModel extends Equatable {
  const OrderAddOnLineModel({
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String name;
  final double price;
  final int quantity;

  double get lineTotal => price * quantity;

  factory OrderAddOnLineModel.fromJson(Map<String, dynamic> json) {
    return OrderAddOnLineModel(
      name: json['name'] as String? ?? 'Add-on',
      price: OrderLineItemModel._toDouble(json['price']),
      quantity: OrderLineItemModel._toInt(json['quantity']) ?? 1,
    );
  }

  @override
  List<Object?> get props => [name, price, quantity];
}
