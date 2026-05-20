import 'package:flutter_application_1/features/card_scanner/parser/luhn_validator.dart';
import 'package:flutter_test/flutter_test.dart';



void main() {
  test('Valid card number passes Luhn validation', () {
    expect(
      LuhnValidator.isValidCard(
        '4111111111111111',
      ),
      true,
    );
  });

  test('Invalid card number fails Luhn validation', () {
    expect(
      LuhnValidator.isValidCard(
        '1234567890123456',
      ),
      false,
    );
  });
}