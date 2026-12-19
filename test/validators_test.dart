import 'package:flutter_test/flutter_test.dart';
import 'package:kindkonnect/image_utils.dart';
import 'package:kindkonnect/validators.dart';

void main() {
  group('isValidEmail', () {
    test('accepts normal addresses', () {
      expect(isValidEmail('a@b.com'), isTrue);
      expect(isValidEmail('  a@b.com  '), isTrue);
    });
    test('rejects bad addresses', () {
      expect(isValidEmail('a@b'), isFalse);
      expect(isValidEmail('a b@c.com'), isFalse);
      expect(isValidEmail(''), isFalse);
    });
  });

  group('normalizePhone', () {
    test('accepts Indian mobile numbers in common formats', () {
      expect(normalizePhone('9876543210'), '9876543210');
      expect(normalizePhone('98765 43210'), '9876543210');
      expect(normalizePhone('+91 98765-43210'), '9876543210');
    });
    test('rejects invalid numbers', () {
      expect(normalizePhone('5876543210'), isNull);
      expect(normalizePhone('98765'), isNull);
      expect(normalizePhone('abcdefghij'), isNull);
    });
  });

  group('isValidPincode', () {
    test('needs 6 digits and cannot start with 0', () {
      expect(isValidPincode('400072'), isTrue);
      expect(isValidPincode('040072'), isFalse);
      expect(isValidPincode('4000'), isFalse);
    });
  });

  group('image links', () {
    test('Google Drive share links become direct image links', () {
      expect(
        normalizeImageUrl('https://drive.google.com/file/d/1AbC_dEf-123/view?usp=sharing'),
        'https://drive.google.com/thumbnail?id=1AbC_dEf-123&sz=w1000',
      );
      expect(
        normalizeImageUrl('https://drive.google.com/open?id=XYZ789'),
        'https://drive.google.com/thumbnail?id=XYZ789&sz=w1000',
      );
    });
    test('normal links are left alone', () {
      expect(normalizeImageUrl('https://example.com/a.jpg'), 'https://example.com/a.jpg');
      expect(normalizeImageUrl(''), '');
    });
    test('only https links are valid', () {
      expect(isValidImageUrl('https://example.com/a.jpg'), isTrue);
      expect(isValidImageUrl('http://example.com/a.jpg'), isFalse);
      expect(isValidImageUrl('hello'), isFalse);
    });
  });
}
