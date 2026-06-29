class NormalizeTextUseCase {
  String call(String text) {
    if (text.isEmpty) return text;
    
    return text
        .replaceAll(RegExp(r'[إأآا]'), 'ا')
        .replaceAll(RegExp(r'[ةه]'), 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), ''); // Remove diacritics (tashkeel)
  }
}
