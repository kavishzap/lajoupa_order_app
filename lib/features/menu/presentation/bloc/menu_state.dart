import 'package:equatable/equatable.dart';

import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';

enum ProductSortOption {
  nameAsc,
  nameDesc,
  priceLowHigh,
  priceHighLow,
}

extension ProductSortOptionLabel on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.nameAsc:
        return 'Alphabetical A-Z';
      case ProductSortOption.nameDesc:
        return 'Alphabetical Z-A';
      case ProductSortOption.priceLowHigh:
        return 'Price Low to High';
      case ProductSortOption.priceHighLow:
        return 'Price High to Low';
    }
  }
}

enum MenuStatus { initial, loading, loaded, error }

class MenuState extends Equatable {
  const MenuState({
    this.status = MenuStatus.initial,
    this.categories = const [],
    this.products = const [],
    this.filteredProducts = const [],
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.sortOption = ProductSortOption.nameAsc,
    this.errorMessage,
  });

  final MenuStatus status;
  final List<CategoryModel> categories;
  final List<ProductModel> products;
  final List<ProductModel> filteredProducts;
  final String selectedCategory;
  final String searchQuery;
  final ProductSortOption sortOption;
  final String? errorMessage;

  List<CategoryModel> get menuCategories {
    final eveningCategoryNames = products
        .where(
          (product) =>
              _isMenuProduct(product) && product.isEveningProduct,
        )
        .map((product) => (product.productCategory ?? '').trim().toLowerCase())
        .where((name) => name.isNotEmpty)
        .toSet();

    return categories
        .where(
          (category) =>
              category.categoryName.trim().toLowerCase() != 'add on' &&
              eveningCategoryNames
                  .contains(category.categoryName.trim().toLowerCase()),
        )
        .toList();
  }

  bool get hasCategories => menuCategories.isNotEmpty;
  bool get hasProducts => products.any(
        (product) => _isMenuProduct(product) && product.isEveningProduct,
      );
  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;
  bool get hasResults => filteredProducts.isNotEmpty;

  MenuState copyWith({
    MenuStatus? status,
    List<CategoryModel>? categories,
    List<ProductModel>? products,
    List<ProductModel>? filteredProducts,
    String? selectedCategory,
    String? searchQuery,
    ProductSortOption? sortOption,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MenuState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        products,
        filteredProducts,
        selectedCategory,
        searchQuery,
        sortOption,
        errorMessage,
      ];
}

bool _isMenuProduct(ProductModel product) {
  return (product.productCategory ?? '').trim().toLowerCase() != 'add on';
}
