extension StringExtensions on String {
  /// Uppercases the first Unicode code point and preserves the rest of the string.
  String capitalizeFirst() {
    if (isEmpty) return this;
    final firstCharacter = String.fromCharCode(runes.first);
    return '${firstCharacter.toUpperCase()}${substring(firstCharacter.length)}';
  }
}
