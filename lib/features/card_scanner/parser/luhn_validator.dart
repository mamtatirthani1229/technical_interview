class LuhnValidator {
  static bool isValidCard(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'\s+'), '');

    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }

    int sum = 0;
    bool alternate = false;

    for (int i = cleaned.length - 1; i >= 0; i--) {
      int n = int.parse(cleaned[i]);

      if (alternate) {
        n *= 2;

        if (n > 9) {
          n -= 9;
        }
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}