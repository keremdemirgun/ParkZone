import 'package:flutter_test/flutter_test.dart';
import 'package:parkzone/core/utils/formatters.dart';
import 'package:parkzone/core/utils/validators.dart';

void main() {
  group('PzValidators', () {
    test('normalizes plates by stripping spaces/dashes and uppercasing', () {
      expect(PzValidators.normalizePlate(' 34 abc-123 '), '34ABC123');
      expect(PzValidators.normalizePlate('06-xyz 99'), '06XYZ99');
    });

    test('validates plates according to backend 5-12 alphanumeric rule', () {
      expect(PzValidators.isValidPlate('34 abc 123'), isTrue);
      expect(PzValidators.isValidPlate('34PZ1234'), isTrue);
      expect(PzValidators.isValidPlate('12AB'), isFalse); // too short
      expect(PzValidators.isValidPlate('34ABC12345678'), isFalse); // too long
      expect(PzValidators.isValidPlate('34!@#123'), isFalse);
    });

    test('validates usernames, emails, and passwords', () {
      expect(PzValidators.isValidUsername('kerem_parkzone'), isTrue);
      expect(PzValidators.isValidUsername('ab'), isFalse);
      expect(PzValidators.isValidUsername('bad user'), isFalse);

      expect(PzValidators.isValidEmail('kerem@example.com'), isTrue);
      expect(PzValidators.isValidEmail('not-an-email'), isFalse);

      expect(PzValidators.isValidPassword('123456'), isTrue);
      expect(PzValidators.isValidPassword('12345'), isFalse);
    });

    test('formats TR plates nicely for UI display', () {
      expect(formatPlateDisplay('34abc123'), '34 ABC 123');
      expect(formatPlateDisplay('06xyz99'), '06 XYZ 99');
    });
  });
}
