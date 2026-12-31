const _groups = {
  'a': 'àáảãạăằắẳẵặâầấẩẫậ',
  'e': 'èéẻẽẹêềếểễệ',
  'i': 'ìíỉĩị',
  'o': 'òóỏõọôồốổỗộơờớởỡợ',
  'u': 'ùúủũụưừứửữự',
  'y': 'ỳýỷỹỵ',
  'd': 'đ',
};

final _plain = {
  for (final MapEntry(:key, :value) in _groups.entries)
    for (final c in value.split('')) c: key,
};

/// Dấu viết tách rời khỏi chữ cái (một số bàn phím gõ ra kiểu này).
final _marks = RegExp('[\u0300-\u036f]');

/// "Nhuộm Tóc" -> "nhuom toc"
String removeAccents(String text) => text
    .toLowerCase()
    .replaceAll(_marks, '')
    .split('')
    .map((c) => _plain[c] ?? c)
    .join();

/// [text] có chứa đủ các từ trong [query] không, bỏ qua dấu và hoa thường.
bool matchesSearch(String text, String query) {
  final plain = removeAccents(text);
  return removeAccents(query)
      .split(RegExp(r'\s+'))
      .every((word) => plain.contains(word));
}
