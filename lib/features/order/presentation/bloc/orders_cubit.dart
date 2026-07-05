import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/order_repository.dart';
import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required OrderRepository repository})
      : _repository = repository,
        super(const OrdersState());

  final OrderRepository _repository;

  Future<void> loadOrders() async {
    emit(state.copyWith(status: OrdersStatus.loading, clearError: true));

    try {
      final orders = await _repository.getOrdersLast24Hours();
      emit(
        state.copyWith(
          status: OrdersStatus.loaded,
          orders: orders,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OrdersStatus.error,
          errorMessage: 'Could not load orders. Please try again.',
        ),
      );
    }
  }

  void updateTableFilter(String value) {
    emit(state.copyWith(tableFilter: value));
  }

  void updateNameFilter(String value) {
    emit(state.copyWith(nameFilter: value));
  }

  void clearFilters() {
    emit(state.copyWith(clearFilters: true));
  }
}
