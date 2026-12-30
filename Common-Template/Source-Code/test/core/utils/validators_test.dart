import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('requiredText rejects null and whitespace', () {
      expect(Validators.requiredText(null), isNotNull);
      expect(Validators.requiredText('   '), isNotNull);
      expect(Validators.requiredText('Valid'), isNull);
    });

    test('minLength enforces minimum trimmed character count', () {
      expect(Validators.minLength('ab', 3, fieldName: 'Title'), isNotNull);
      expect(Validators.minLength('  ab  ', 3, fieldName: 'Title'), isNotNull);
      expect(Validators.minLength('abc', 3, fieldName: 'Title'), isNull);
    });

    test('positiveInteger accepts only integers > 0', () {
      expect(Validators.positiveInteger('0'), isNotNull);
      expect(Validators.positiveInteger('-3'), isNotNull);
      expect(Validators.positiveInteger('abc'), isNotNull);
      expect(Validators.positiveInteger('5'), isNull);
    });

    test('email validates basic email format', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });
  });
}
