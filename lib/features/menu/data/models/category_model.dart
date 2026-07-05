import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  const CategoryModel({
    required this.id,
    required this.categoryName,
    required this.categoryCompanyEmail,
    this.categoryDescription,
  });

  final String id;
  final String categoryName;
  final String categoryCompanyEmail;
  final String? categoryDescription;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      categoryName: json['category_name'] as String? ?? '',
      categoryCompanyEmail: json['category_company_email'] as String? ?? '',
      categoryDescription: json['category_description'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        categoryName,
        categoryCompanyEmail,
        categoryDescription,
      ];
}
