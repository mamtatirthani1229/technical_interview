import 'package:flutter_application_1/models/bank_details.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    String accountNumber = '';
    String ifscCode = '';
    String accountHolderName = '';

    final lines = rawText
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    /// =========================
    /// IFSC CODE
    /// =========================

    for (int i = 0; i < lines.length; i++) {
      final current = lines[i].toUpperCase();

      if (current.contains('IFSC')) {
        /// check next line
        if (i + 1 < lines.length) {
          String next = lines[i + 1].replaceAll('O', '0').trim();

          final ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

          if (ifscRegex.hasMatch(next)) {
            ifscCode = next;
            break;
          }
        }
      }
    }

    /// fallback IFSC search
    if (ifscCode.isEmpty) {
      final ifscRegex = RegExp(
        r'\b[A-Z]{4}0[A-Z0-9]{6}\b',
        caseSensitive: false,
      );

      for (final line in lines) {
        final cleaned = line.replaceAll('O', '0').toUpperCase();

        final match = ifscRegex.firstMatch(cleaned);

        if (match != null) {
          ifscCode = match.group(0)!;
          break;
        }
      }
    }

    /// =========================
    /// ACCOUNT NUMBER
    /// =========================

    for (int i = 0; i < lines.length; i++) {
      final current = lines[i].toUpperCase();

      if (current.contains('ACCOUNT NUMBER') ||
          current.contains('ACCOUNT NO') ||
          current.contains('A/C')) {
        if (i + 1 < lines.length) {
          final next = lines[i + 1];

          final match = RegExp(r'\b\d{10,18}\b').firstMatch(next);

          if (match != null) {
            accountNumber = match.group(0)!;
            break;
          }
        }
      }
    }

    /// fallback account number
    if (accountNumber.isEmpty) {
      for (final line in lines) {
        if (line.contains('Phone') || line.contains('MICR')) {
          continue;
        }

        final match = RegExp(r'\b\d{10,18}\b').firstMatch(line);

        if (match != null) {
          accountNumber = match.group(0)!;
          break;
        }
      }
    }

    final ignoreWords = [
      'BANK',
      'BRANCH',
      'ADDRESS',
      'ROAD',
      'STREET',
      'AREA',
      'COLONY',
      'SOCIETY',
      'IFSC',
      'MICR',
      'PHONE',
      'MOBILE',
      'ACCOUNT',
      'CUSTOMER',
      'EMAIL',
      'INDIA',
      'NOMINEE',
      'NOM INEE',
      'DATE',
      'YES',
      'NO',
    ];

    for (int i = 0; i < lines.length; i++) {
      final current = lines[i].toUpperCase();

      if (current.contains('ACCOUNT NAME') ||
          current.contains('A/C NAME') ||
          current.contains('CUSTOMER NAME')) {
        // Increased window to i + 15 to account for column desync where
        // OCR reads all labels first, then all values.
        for (int j = i + 1; j < lines.length && j <= i + 15; j++) {
          final candidate = lines[j].trim();
          final upperCandidate = candidate.toUpperCase();

          bool invalid = ignoreWords.any(
            (word) => upperCandidate.contains(word),
          );

          if (invalid) continue;

          // Avoid strings with numbers
          if (RegExp(r'\d').hasMatch(candidate)) continue;

          // Ensure it's formatted like a name (Only letters, spaces, and periods)
          bool isValidName =
              RegExp(r'^[A-Z .]+$').hasMatch(upperCandidate) &&
              upperCandidate.split(' ').length >= 2 &&
              candidate.length > 4 &&
              candidate.length < 40;

          if (isValidName) {
            accountHolderName = candidate;
            break;
          }
        }
      }

      if (accountHolderName.isNotEmpty) break;
    }

    // Fallback logic
    if (accountHolderName.isEmpty) {
      for (final line in lines) {
        final upper = line.toUpperCase();
        bool invalid = ignoreWords.any((word) => upper.contains(word));

        if (invalid) continue;
        if (RegExp(r'\d').hasMatch(line)) continue;

        if (RegExp(r'^[A-Z .]+$').hasMatch(upper) &&
            upper.split(' ').length >= 2 &&
            upper.length > 5 &&
            upper.length < 40) {
          accountHolderName = line.trim();
          break;
        }
      }
    }

    return BankDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
    );
  }
}
