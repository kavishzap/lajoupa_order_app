import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.productCompanyEmail,
    required this.productName,
    this.productDescription,
    required this.productSellingPrice,
    this.productManufacturingPrice,
    this.productCode,
    this.productImage,
    this.productCategory,
    this.productQty,
    this.day,
    this.evening,
    this.supplier,
  });

  final String id;
  final String productCompanyEmail;
  final String productName;
  final String? productDescription;
  final double productSellingPrice;
  final double? productManufacturingPrice;
  final String? productCode;
  final String? productImage;
  final String? productCategory;
  final int? productQty;
  final bool? day;
  final bool? evening;
  final String? supplier;

  bool get isEveningProduct => evening == true;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      productCompanyEmail: json['product_company_email'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      productDescription: json['product_description'] as String?,
      productSellingPrice:
          _parseDouble(json['product_selling_price']),
      productManufacturingPrice:
          _parseNullableDouble(json['product_manufacturing_price']),
      productCode: json['product_code'] as String?,
      productImage: json['product_image'] as String?,
      productCategory: json['product_category'] as String?,
      productQty: _parseNullableInt(json['product_qty']),
      day: _parseNullableBool(json['day']),
      evening: _parseNullableBool(json['evening']),
      supplier: json['supplier'] as String?,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static bool? _parseNullableBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    final normalized = value.toString().trim().toLowerCase();
    if (normalized.isEmpty) return null;
    if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
      return true;
    }
    if (normalized == 'false' || normalized == '0' || normalized == 'no') {
      return false;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        id,
        productCompanyEmail,
        productName,
        productDescription,
        productSellingPrice,
        productManufacturingPrice,
        productCode,
        productImage,
        productCategory,
        productQty,
        day,
        evening,
        supplier,
      ];
}
