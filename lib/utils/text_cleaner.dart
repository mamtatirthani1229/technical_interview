class TextCleaner {
  static String cleanOCRText(String text) {
    return text
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('|', '1')
        .replaceAll('S', '5');
  }
}