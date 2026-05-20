import 'package:flutter_application_1/features/card_scanner/parser/card_parser.dart';
import 'package:flutter_test/flutter_test.dart';



void main() {
  test('Card parser extracts valid card details', () {
    const raw = '''
    JOHN DOE
    4111 1111 1111 1111
    12/25
    ''';

    final result = CardParser.parseCard(raw);

    expect(result.cardNumber, '4111111111111111');
    expect(result.expiryDate, '12/25');
    expect(result.cardHolderName, 'JOHN DOE');
  });
}