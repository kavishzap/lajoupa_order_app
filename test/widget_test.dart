import 'package:flutter_test/flutter_test.dart';

import 'package:lajoupa_app/core/utils/validators.dart';

void main() {
  group('AuthValidators', () {
    test('email rejects invalid addresses', () {
      expect(AuthValidators.email('invalid'), isNotNull);
      expect(AuthValidators.email('user@example.com'), isNull);
    });

    test('mpin requires exactly 4 digits', () {
      expect(AuthValidators.mpin('123'), isNotNull);
      expect(AuthValidators.mpin('1234'), isNull);
      expect(AuthValidators.mpin('12ab'), isNotNull);
    });

    test('confirmMpin must match original', () {
      expect(AuthValidators.confirmMpin('1234', '1234'), isNull);
      expect(AuthValidators.confirmMpin('1235', '1234'), isNotNull);
    });
  });
}
