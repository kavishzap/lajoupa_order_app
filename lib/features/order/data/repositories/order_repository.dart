import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../menu/presentation/bloc/cart_cubit.dart';
import '../models/order_model.dart';

typedef KitchenOrderChanged = void Function(OrderModel order);
typedef KitchenOrderRemoved = void Function(int orderId);

class OrderRepository {
  OrderRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  RealtimeChannel? _kitchenOrdersChannel;

  static const _kitchenWindow = Duration(hours: 24);

  String get _companyEmail {
    final email = _client.auth.currentUser?.email;
    if (email == null || email.isEmpty) {
      throw const AuthException('No authenticated company email found.');
    }
    return email;
  }

  Future<String> createOrder({
    required List<CartItem> items,
    required String table,
    required String reference,
    String discount = '0',
  }) async {
    final now = DateTime.now();
    final total = _calculateTotal(items);
    final profit = _calculateProfit(items);
    final isDay = now.hour >= 6 && now.hour < 18;

    final response = await _client
        .from('orders')
        .insert({
          'order_date': now.toIso8601String().split('T').first,
          'order_company_email': _companyEmail,
          'order_items': jsonEncode(items.map((item) => item.toJson()).toList()),
          'order_total': total.toStringAsFixed(2),
          'order_profit': profit.toStringAsFixed(2),
          'status': false,
          'table': table,
          'reference': reference,
          'day': isDay,
          'night': !isDay,
          'discount': discount,
        })
        .select('id')
        .single();

    final orderId = response['id'];
    final orderNumber = 'ORD-$orderId';

    await _client
        .from('orders')
        .update({'order_number': orderNumber})
        .eq('id', orderId)
        .eq('order_company_email', _companyEmail);

    return orderNumber;
  }

  Future<List<OrderModel>> getOrdersLast48Hours() async {
    final cutoff = DateTime.now().subtract(const Duration(hours: 48));

    final response = await _client
        .from('orders')
        .select()
        .eq('order_company_email', _companyEmail)
        .gte('created_at', cutoff.toUtc().toIso8601String())
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Kept for callers that still expect the old name.
  Future<List<OrderModel>> getOrdersLast24Hours() => getOrdersLast48Hours();

  Future<List<OrderModel>> getPendingOrders() async {
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));

    final response = await _client
        .from('orders')
        .select()
        .eq('order_company_email', _companyEmail)
        .eq('status', false)
        .gte('created_at', cutoff.toUtc().toIso8601String())
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> completeOrder(int orderId) async {
    await _client
        .from('orders')
        .update({'status': true})
        .eq('id', orderId)
        .eq('order_company_email', _companyEmail);
  }

  /// Deletes a pending order only (`status = false`).
  Future<void> deletePendingOrder(int orderId) async {
    await _client
        .from('orders')
        .delete()
        .eq('id', orderId)
        .eq('order_company_email', _companyEmail)
        .eq('status', false);
  }

  void subscribeToKitchenOrders({
    required KitchenOrderChanged onChanged,
    required KitchenOrderRemoved onRemoved,
  }) {
    unsubscribeFromKitchenOrders();

    final channelName =
        'kitchen_orders_${_companyEmail.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}';
    _kitchenOrdersChannel = _client.channel(channelName);

    final companyFilter = PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'order_company_email',
      value: _companyEmail,
    );

    void handleUpsert(PostgresChangePayload payload) {
      final order = _orderFromRecord(payload.newRecord);
      if (order == null) return;

      if (order.status) {
        onRemoved(order.id);
        return;
      }

      if (_isWithinKitchenWindow(order)) {
        onChanged(order);
      }
    }

    _kitchenOrdersChannel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'orders',
          filter: companyFilter,
          callback: handleUpsert,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'orders',
          filter: companyFilter,
          callback: handleUpsert,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'orders',
          filter: companyFilter,
          callback: (payload) {
            final id = _parseOrderId(payload.oldRecord['id']);
            if (id != null) onRemoved(id);
          },
        )
        .subscribe();
  }

  void unsubscribeFromKitchenOrders() {
    final channel = _kitchenOrdersChannel;
    if (channel == null) return;

    _client.removeChannel(channel);
    _kitchenOrdersChannel = null;
  }

  OrderModel? _orderFromRecord(Map<String, dynamic> record) {
    if (record.isEmpty) return null;

    try {
      return OrderModel.fromJson(record);
    } catch (_) {
      return null;
    }
  }

  int? _parseOrderId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  bool _isWithinKitchenWindow(OrderModel order) {
    final createdAt = order.createdAt;
    if (createdAt == null) return true;

    final cutoff = DateTime.now().subtract(_kitchenWindow);
    return !createdAt.isBefore(cutoff);
  }

  double _calculateTotal(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.lineTotal);
  }

  double _calculateProfit(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.lineProfit);
  }
}
