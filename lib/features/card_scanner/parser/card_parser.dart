import 'package:flutter_application_1/models/card_details.dart';

import 'luhn_validator.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    /// =========================
    /// OCR TEXT CLEANING
    /// =========================

    String text = rawText
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('|', '1');

    final cleanedText = text
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    String cardNumber = '';
    String expiryDate = '';
    String cardHolder = '';

    /// =========================
    /// CARD NUMBER EXTRACTION
    /// =========================

    final lines = text.split('\n');

    List<String> possibleCards = [];

    for (final line in lines) {
      final cleanedLine = line.trim();

      /// Match card-like patterns
      final match = RegExp(
        r'(?:\d[\s-]*){13,19}',
      ).firstMatch(cleanedLine);

      if (match != null) {
        final digits = match
            .group(0)!
            .replaceAll(RegExp(r'[^0-9]'), '');

        /// Valid card lengths
        if (digits.length >= 13 &&
            digits.length <= 19) {
          possibleCards.add(digits);
        }
      }
    }

    /// Remove duplicates
    possibleCards = possibleCards.toSet().toList();

    /// Prefer 16 digit cards first
    possibleCards.sort((a, b) {
      int scoreA = a.length == 16 ? 1 : 0;
      int scoreB = b.length == 16 ? 1 : 0;

      return scoreB.compareTo(scoreA);
    });

    /// First try Luhn-valid cards
    for (final card in possibleCards) {
      if (LuhnValidator.isValidCard(card)) {
        cardNumber = card;
        break;
      }
    }

    /// fallback if OCR damaged one digit
    if (cardNumber.isEmpty &&
        possibleCards.isNotEmpty) {
      cardNumber = possibleCards.first;
    }

    /// =========================
    /// EXPIRY DATE EXTRACTION
    /// =========================

    final expiryRegex = RegExp(
      r'(0[1-9]|1[0-2])[\/\- ]?([0-9]{2})',
    );

    final expiryMatch =
        expiryRegex.firstMatch(cleanedText);

    if (expiryMatch != null) {
      expiryDate =
          '${expiryMatch.group(1)}/${expiryMatch.group(2)}';
    }

    /// =========================
    /// CARD HOLDER NAME
    /// =========================

    final ignoreWords = [
      'VISA',
      'MASTERCARD',
      'VALID',
      'THRU',
      'BANK',
      'DEBIT',
      'CREDIT',
      'PLATINUM',
      'CARD',
      'INDIA',
      'INTERNATIONAL',
      'UNION',
    ];

    for (final line in lines) {
      final trimmed = line.trim();

      if (trimmed.isEmpty) continue;

      final upper = trimmed.toUpperCase();

      /// ignore unwanted lines
      bool invalid = ignoreWords.any(
        (word) => upper.contains(word),
      );

      if (invalid) continue;

      /// avoid numeric lines
      if (RegExp(r'\d').hasMatch(trimmed)) {
        continue;
      }

      /// probable card holder name
      if (RegExp(r'^[A-Z ]+$').hasMatch(upper) &&
          upper.length > 4 &&
          upper.length < 30) {
        cardHolder = trimmed;
        break;
      }
    }

    return CardDetails(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cardHolderName: cardHolder,
    );
  }

  static String maskCardNumber(
    String cardNumber,
  ) {
    if (cardNumber.length < 4) {
      return cardNumber;
    }

    final last4 =
        cardNumber.substring(cardNumber.length - 4);

    return 'XXXX XXXX XXXX $last4';
  }
}