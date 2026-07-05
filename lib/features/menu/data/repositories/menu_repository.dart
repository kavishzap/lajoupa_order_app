import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';

class MenuRepository {
  MenuRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _companyEmail {
    final email = _client.auth.currentUser?.email;
    if (email == null || email.isEmpty) {
      throw const AuthException('No authenticated company email found.');
    }
    return email;
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _client
        .from('categories')
        .select()
        .eq('category_company_email', _companyEmail)
        .order('category_name', ascending: true);

    return (response as List)
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> getProducts() async {
    final response = await _client
        .from('products')
        .select()
        .eq('product_company_email', _companyEmail)
        .order('product_name', ascending: true);

    return (response as List)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    final response = await _client
        .from('products')
        .select()
        .eq('product_company_email', _companyEmail)
        .eq('product_category', category)
        .order('product_name', ascending: true);

    return (response as List)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(String keyword) async {
    final response = await _client
        .from('products')
        .select()
        .eq('product_company_email', _companyEmail)
        .ilike('product_name', '%$keyword%')
        .order('product_name', ascending: true);

    return (response as List)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static const addOnCategoryName = 'Add On';

  Future<List<ProductModel>> getAddOnProducts() async {
    return getProductsByCategory(addOnCategoryName);
  }

  static bool isAddOnProduct(ProductModel product) {
    return product.productCategory?.trim().toLowerCase() ==
        addOnCategoryName.toLowerCase();
  }

  static bool isAddOnCategoryName(String name) {
    return name.trim().toLowerCase() == addOnCategoryName.toLowerCase();
  }
}
