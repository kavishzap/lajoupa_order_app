import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_addon_model.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.category,
    this.manufacturingPrice,
    this.specialInstructions = '',
    this.image,
    this.addOns = const [],
  });

  final String productId;
  final String productName;
  final double price;
  final double? manufacturingPrice;
  final int quantity;
  final String category;
  final String specialInstructions;
  final String? image;
  final List<CartAddOn> addOns;

  double get addOnsTotal =>
      addOns.fold(0.0, (sum, addon) => sum + addon.lineTotal);

  double get unitTotal => price + addOnsTotal;

  double get lineTotal => unitTotal * quantity;

  double get lineProfit {
    final baseCost = manufacturingPrice ?? 0;
    final addOnCost = addOns.fold(
      0.0,
      (sum, addon) => sum + (addon.manufacturingPrice ?? 0) * addon.quantity,
    );
    return lineTotal - ((baseCost + addOnCost) * quantity);
  }

  String get cartKey {
    final addonKey =
        addOns.map((a) => '${a.productId}:${a.quantity}').join('|');
    return '$productId|$specialInstructions|$addonKey';
  }

  CartItem copyWith({
    int? quantity,
    String? specialInstructions,
    List<CartAddOn>? addOns,
  }) {
    return CartItem(
      productId: productId,
      productName: productName,
      price: price,
      manufacturingPrice: manufacturingPrice,
      quantity: quantity ?? this.quantity,
      category: category,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      image: image,
      addOns: addOns ?? this.addOns,
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name': productName,
        'price': price,
        'manufacturing_price': manufacturingPrice,
        'quantity': quantity,
        'category': category,
        'special_instructions': specialInstructions,
        'image': image,
        'add_ons': addOns.map((addon) => addon.toJson()).toList(),
        'line_total': lineTotal,
      };

  @override
  List<Object?> get props => [
        productId,
        productName,
        price,
        manufacturingPrice,
        quantity,
        category,
        specialInstructions,
        image,
        addOns,
      ];
}

class CartState extends Equatable {
  const CartState({
    this.items = const [],
    this.tableNumber = '',
    this.customerName = '',
    this.isSubmitting = false,
    this.submitError,
  });

  final List<CartItem> items;
  final String tableNumber;
  final String customerName;
  final bool isSubmitting;
  final String? submitError;

  int get totalItems =>
      items.fold(0, (total, item) => total + item.quantity);

  double get subtotal =>
      items.fold(0.0, (total, item) => total + item.lineTotal);

  bool get canSubmit =>
      items.isNotEmpty &&
      tableNumber.trim().isNotEmpty &&
      customerName.trim().isNotEmpty;

  CartState copyWith({
    List<CartItem>? items,
    String? tableNumber,
    String? customerName,
    bool? isSubmitting,
    String? submitError,
    bool clearSubmitError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      tableNumber: tableNumber ?? this.tableNumber,
      customerName: customerName ?? this.customerName,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: clearSubmitError ? null : submitError ?? this.submitError,
    );
  }

  @override
  List<Object?> get props => [
        items,
        tableNumber,
        customerName,
        isSubmitting,
        submitError,
      ];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addItem(CartItem item) {
    final existingIndex = state.items.indexWhere(
      (cartItem) => cartItem.cartKey == item.cartKey,
    );

    if (existingIndex >= 0) {
      final updated = List<CartItem>.from(state.items);
      final existing = updated[existingIndex];
      updated[existingIndex] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
      emit(state.copyWith(items: updated, clearSubmitError: true));
      return;
    }

    emit(state.copyWith(
      items: [...state.items, item],
      clearSubmitError: true,
    ));
  }

  void removeItem(int index) {
    if (index < 0 || index >= state.items.length) return;
    final updated = List<CartItem>.from(state.items)..removeAt(index);
    emit(state.copyWith(items: updated));
  }

  void updateQuantity(int index, int quantity) {
    if (index < 0 || index >= state.items.length || quantity < 1) return;
    final updated = List<CartItem>.from(state.items);
    updated[index] = updated[index].copyWith(quantity: quantity);
    emit(state.copyWith(items: updated));
  }

  void updateTableNumber(String value) {
    emit(state.copyWith(tableNumber: value, clearSubmitError: true));
  }

  void updateCustomerName(String value) {
    emit(state.copyWith(customerName: value, clearSubmitError: true));
  }

  void setSubmitting(bool value) {
    emit(state.copyWith(isSubmitting: value));
  }

  void setSubmitError(String? message) {
    emit(state.copyWith(submitError: message));
  }

  void clearCart() {
    emit(const CartState());
  }
}
