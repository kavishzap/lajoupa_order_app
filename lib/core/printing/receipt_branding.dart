import '../../features/company/data/models/company_model.dart';

class ReceiptBranding {
  const ReceiptBranding({
    this.companyUsername = '',
    this.address,
    this.companyLogo,
  });

  final String companyUsername;
  final String? address;
  final String? companyLogo;

  factory ReceiptBranding.fromCompany(CompanyModel? company) {
    if (company == null) return const ReceiptBranding();
    return ReceiptBranding(
      companyUsername: company.companyUsername,
      address: company.address,
      companyLogo: company.companyLogo,
    );
  }
}
