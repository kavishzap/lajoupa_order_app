import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/menu_repository.dart';
import 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  MenuCubit({required MenuRepository repository})
      : _repository = repository,
        super(const MenuState());

  final MenuRepository _repository;

  Future<void> loadMenu() async {
    emit(state.copyWith(status: MenuStatus.loading, clearError: true));

    try {
      final categories = await _repository.getCategories();
      final products = await _repository.getProducts();

      final nextState = state.copyWith(
        status: MenuStatus.loaded,
        categories: categories,
        products: products,
        clearError: true,
      );

      emit(_applyFilters(nextState));
    } catch (e) {
      emit(
        state.copyWith(
          status: MenuStatus.error,
          errorMessage: 'Could not load menu. Please try again.',
        ),
      );
    }
  }

  void selectCategory(String category) {
    emit(_applyFilters(state.copyWith(selectedCategory: category)));
  }

  void updateSearch(String query) {
    emit(_applyFilters(state.copyWith(searchQuery: query)));
  }

  void updateSort(ProductSortOption option) {
    emit(_applyFilters(state.copyWith(sortOption: option)));
  }

  List<ProductModel> get addOnProducts => state.products
      .where(MenuRepository.isAddOnProduct)
      .where((product) => product.isEveningProduct)
      .toList();

  MenuState _applyFilters(MenuState current) {
    final availableCategories = current.menuCategories
        .map((category) => category.categoryName.trim().toLowerCase())
        .toSet();

    if (current.selectedCategory != 'All' &&
        !availableCategories
            .contains(current.selectedCategory.trim().toLowerCase())) {
      current = current.copyWith(selectedCategory: 'All');
    }

    var filtered = current.products
        .where((product) => !MenuRepository.isAddOnProduct(product))
        .where((product) => product.isEveningProduct)
        .toList();

    if (current.selectedCategory != 'All') {
      filtered = filtered
          .where(
            (product) =>
                (product.productCategory ?? '').trim().toLowerCase() ==
                current.selectedCategory.trim().toLowerCase(),
          )
          .toList();
    }

    final query = current.searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered
          .where(
            (product) => product.productName.toLowerCase().contains(query),
          )
          .toList();
    }

    switch (current.sortOption) {
      case ProductSortOption.nameAsc:
        filtered.sort(
          (a, b) => a.productName
              .toLowerCase()
              .compareTo(b.productName.toLowerCase()),
        );
      case ProductSortOption.nameDesc:
        filtered.sort(
          (a, b) => b.productName
              .toLowerCase()
              .compareTo(a.productName.toLowerCase()),
        );
      case ProductSortOption.priceLowHigh:
        filtered.sort(
          (a, b) =>
              a.productSellingPrice.compareTo(b.productSellingPrice),
        );
      case ProductSortOption.priceHighLow:
        filtered.sort(
          (a, b) =>
              b.productSellingPrice.compareTo(a.productSellingPrice),
        );
    }

    return current.copyWith(filteredProducts: filtered);
  }
}
