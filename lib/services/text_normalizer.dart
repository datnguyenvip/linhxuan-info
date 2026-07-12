class TextNormalizer {
  TextNormalizer._();

  static String normalize(String input) {
    var value = input.toLowerCase().trim();
    const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const to =   'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    for (var i = 0; i < from.length; i++) {
      value = value.replaceAll(from[i], to[i]);
    }
    value = value.replaceAll('-', ' ');
    value = value.replaceAll(RegExp(r'\s+'), ' ');
    value = value.replaceAllMapped(
      RegExp(r'kp\s*(\d+)'),
      (match) => 'khu pho ${match.group(1)}',
    );
    value = value.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    value = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return value;
  }
}
