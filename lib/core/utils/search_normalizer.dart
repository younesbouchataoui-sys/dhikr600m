class SearchNormalizer {
  static String normalize(String text) {
    if (text.isEmpty) return text;

    String normalized = text;

    // 1. Remove Tashkeel (Diacritics)
    normalized = normalized.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');

    // 2. Normalize Hamza variants to raw Alif
    normalized = normalized.replaceAll(RegExp(r'[أإآءئؤ]'), 'ا');

    // 3. Normalize Yaa and Alif Maqsura
    normalized = normalized.replaceAll('ى', 'ي');

    // 4. Normalize Taa Marbuta and Haa
    normalized = normalized.replaceAll('ة', 'ه');

    // 5. Remove Tatweel
    normalized = normalized.replaceAll('ـ', '');

    return normalized.toLowerCase().trim();
  }

  static bool matches(String query, String target) {
    if (query.isEmpty) return true;
    if (target.isEmpty) return false;

    final normalizedQuery = normalize(query);
    final normalizedTarget = normalize(target);

    // Split query into words to allow partial word matching out of order
    final queryWords = normalizedQuery.split(' ');
    
    for (var word in queryWords) {
      if (word.isNotEmpty && !normalizedTarget.contains(word)) {
        return false;
      }
    }
    return true;
  }

  static RegExp buildRegex(String query) {
    if (query.isEmpty) return RegExp(r'');
    final normalizedQuery = normalize(query);
    final buffer = StringBuffer();
    
    for (int i = 0; i < normalizedQuery.length; i++) {
      final char = normalizedQuery[i];
      if (char == ' ') {
        buffer.write(r'\s+');
      } else {
        if (char == 'ا') {
          buffer.write(r'[أإآءئؤا]');
        } else if (char == 'ي') {
          buffer.write(r'[يى]');
        } else if (char == 'ه') {
          buffer.write(r'[هة]');
        } else {
          buffer.write(char);
        }
        // Allow any number of diacritics/tatweel after each character
        buffer.write(r'[\u064B-\u065F\u0670ـ]*');
      }
    }
    return RegExp(buffer.toString());
  }
}
