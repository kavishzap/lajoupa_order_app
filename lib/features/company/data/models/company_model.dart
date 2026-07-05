import 'package:equatable/equatable.dart';

class CompanyModel extends Equatable {
  const CompanyModel({
    required this.companyUsername,
    this.companyLogo,
    this.address,
  });

  final String companyUsername;
  final String? companyLogo;
  final String? address;

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      companyUsername: json['company_username'] as String? ?? '',
      companyLogo: json['company_logo'] as String?,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company_username': companyUsername,
      'company_logo': companyLogo,
      'address': address,
    };
  }

  @override
  List<Object?> get props => [companyUsername, companyLogo, address];
}
