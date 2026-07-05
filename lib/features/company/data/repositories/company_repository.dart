import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/company_model.dart';

class CompanyRepository {
  CompanyRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _companyEmail {
    final email = _client.auth.currentUser?.email;
    if (email == null || email.isEmpty) {
      throw const AuthException('No authenticated company email found.');
    }
    return email;
  }

  Future<CompanyModel?> getCurrentCompany() async {
    final response = await _client
        .from('companies')
        .select('company_username, company_logo, address')
        .eq('company_email', _companyEmail)
        .maybeSingle();

    if (response == null) return null;
    return CompanyModel.fromJson(response);
  }
}
