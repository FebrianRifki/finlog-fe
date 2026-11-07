import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FormValidators', () {
    test('validates required, email and password rules', () {
      expect(FormValidators.required(''), isNotNull);
      expect(FormValidators.email('bukan-email'), isNotNull);
      expect(FormValidators.email('jane@example.com'), isNull);
      expect(FormValidators.password('short'), isNotNull);
      expect(FormValidators.password('Password123!'), isNull);
      expect(
        FormValidators.passwordConfirmation('Password123!', 'Password123!'),
        isNull,
      );
      expect(
        FormValidators.passwordConfirmation('different', 'Password123!'),
        isNotNull,
      );
    });

    test('amount must be an unsigned integer', () {
      expect(FormValidators.amount('15000000'), isNull);
      expect(FormValidators.amount('12.5'), isNotNull);
      expect(FormValidators.amount('-1'), isNotNull);
      expect(FormValidators.amount(''), isNotNull);
    });
  });
}
