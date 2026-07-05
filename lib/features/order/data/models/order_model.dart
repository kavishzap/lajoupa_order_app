import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'order_line_item_model.dart';

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.orderDate,
    required this.createdAt,
    required this.table,
    required this.reference,
    required this.orderTotal,
    required this.orderProfit,
    required this.status,
    required this.items,
    this.discount,
    this.day,
    this.night,
  });

  final int id;
  final DateTime? orderDate;
  final DateTime? createdAt;
  final String table;
  final String reference;
  final double orderTotal;
  final double orderProfit;
  final bool status;
  final List<OrderLineItemModel> items;
  final double? discount;
  final bool? day;
  final bool? night;

  /// Always derived from the database id — never from stored order_number.
  String get orderNumber => 'ORD-$id';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['order_items'];
    List<OrderLineItemModel> items = [];

    if (itemsRaw is String && itemsRaw.isNotEmpty) {
      final decoded = jsonDecode(itemsRaw);
      if (decoded is List) {
        items = decoded
            .map(
              (item) => OrderLineItemModel.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();
      }
    } else if (itemsRaw is List) {
      items = itemsRaw
          .map(
            (item) => OrderLineItemModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();
    }

    return OrderModel(
      id: _toInt(json['id']) ?? 0,
      orderDate: _parseDate(json['order_date']),
      createdAt: _parseDateTime(json['created_at']),
      table: json['table'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      orderTotal: _toDouble(json['order_total']),
      orderProfit: _toDouble(json['order_profit']),
      status: json['status'] as bool? ?? false,
      items: items,
      discount: json['discount'] != null ? _toDouble(json['discount']) : null,
      day: json['day'] as bool?,
      night: json['night'] as bool?,
    );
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

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
        id,
        orderDate,
        createdAt,
        table,
        reference,
        orderTotal,
        orderProfit,
        status,
        items,
        discount,
        day,
        night,
      ];
}
