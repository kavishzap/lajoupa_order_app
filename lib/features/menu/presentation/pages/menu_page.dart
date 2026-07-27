import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/widgets/app_button.dart';
import '../bloc/cart_cubit.dart';
import '../bloc/menu_cubit.dart';
import '../bloc/menu_state.dart';
import '../widgets/add_to_cart_flow.dart';
import '../widgets/cart_badge.dart';
import '../widgets/category_dropdown.dart';
import '../widgets/menu_empty_state.dart';
import '../widgets/menu_shimmer.dart';
import '../widgets/product_list_tile.dart';
import '../widgets/search_bar.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<MenuCubit>().loadMenu();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Menu'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, cartState) {
              return CartBadge(
                count: cartState.totalItems,
                onTap: () => context.goToCart(),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: AppButton(
                label: cartState.totalItems > 0
                    ? 'Proceed to Order (${cartState.totalItems})'
                    : 'Proceed to Order',
                icon: Icons.shopping_bag_outlined,
                isEnabled: cartState.totalItems > 0,
                onPressed: () => context.goToCart(),
              ),
            ),
          );
        },
      ),
      body: BlocBuilder<MenuCubit, MenuState>(
        builder: (context, state) {
          if (state.status == MenuStatus.loading) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: MenuSearchBar(
                    controller: _searchController,
                    onChanged: context.read<MenuCubit>().updateSearch,
                  ),
                ),
                const Expanded(child: MenuShimmer()),
              ],
            );
          }

          if (state.status == MenuStatus.error) {
            return MenuEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load menu',
              message:
                  state.errorMessage ?? 'Something went wrong. Please try again.',
              actionLabel: 'Retry',
              onAction: () => context.read<MenuCubit>().loadMenu(),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: MenuSearchBar(
                  controller: _searchController,
                  onChanged: context.read<MenuCubit>().updateSearch,
                ),
              ),
              const SizedBox(height: 12),
              CategoryDropdown(state: state),
              const SizedBox(height: 8),
              Expanded(child: _buildProductSection(state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductSection(MenuState state) {
    if (!state.hasCategories) {
      return const MenuEmptyState(
        icon: Icons.category_outlined,
        title: 'No categories yet',
        message: 'Categories for your company will appear here.',
      );
    }

    if (!state.hasProducts) {
      return const MenuEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No products yet',
        message: 'Products for your company will appear here.',
      );
    }

    final menuProducts = state.products
        .where(
          (product) =>
              (product.productCategory ?? '').trim().toLowerCase() !=
                  'add on' &&
              product.isEveningProduct,
        )
        .toList();

    if (menuProducts.isEmpty) {
      return const MenuEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No products yet',
        message: 'Products for your company will appear here.',
      );
    }

    if (!state.hasResults) {
      return MenuEmptyState(
        icon: Icons.search_off_rounded,
        title: 'No search results',
        message: state.hasSearchQuery
            ? 'Try a different product name.'
            : 'No products match this category.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      itemCount: state.filteredProducts.length,
      itemBuilder: (context, index) {
        final product = state.filteredProducts[index];
        return ProductListTile(
          product: product,
          onAdd: () => handleAddToCartFlow(
            context: context,
            product: product,
            quantity: 1,
            specialInstructions: '',
          ),
        );
      },
    );
  }
}
