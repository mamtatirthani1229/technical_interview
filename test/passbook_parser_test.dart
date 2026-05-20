import 'package:flutter_application_1/features/passbook_scanner/parser/passbook_parser.dart';
import 'package:flutter_test/flutter_test.dart';



void main() {
  test('Passbook parser extracts details', () {
    const raw = '''
    NAME: RAHUL SHARMA
    ACCOUNT NUMBER 123456789012
    IFSC SBIN0001234
    ''';

    final result = PassbookParser.parsePassbook(raw);

    expect(result.accountHolderName, 'RAHUL SHARMA');
    expect(result.accountNumber, '123456789012');
    expect(result.ifscCode, 'SBIN0001234');
  });
}