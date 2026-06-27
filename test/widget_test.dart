// Unit tests for the form validators. These are pure functions, so they run
// without Firebase. (The app itself uses no automated test suite per the spec;
// this keeps `flutter test` green and documents the validation rules.)

import 'package:children_books_app/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('emailError', () {
    test('rejects empty', () => expect(emailError(''), isNotNull));
    test('rejects malformed', () => expect(emailError('not-an-email'), isNotNull));
    test('accepts valid', () => expect(emailError('a@b.com'), isNull));
  });

  group('passwordError', () {
    test('rejects empty', () => expect(passwordError(''), isNotNull));
    test('rejects < 6 chars', () => expect(passwordError('12345'), isNotNull));
    test('accepts >= 6 chars', () => expect(passwordError('123456'), isNull));
  });

  group('confirmPasswordError', () {
    test('rejects mismatch',
        () => expect(confirmPasswordError('abcdef', 'abcxyz'), isNotNull));
    test('accepts match',
        () => expect(confirmPasswordError('abcdef', 'abcdef'), isNull));
  });
}
