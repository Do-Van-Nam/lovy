/// Calendar days travel as `YYYY-MM-DD` (no time zone): a birthday picked
/// as 14 July must arrive as 14 July whatever the device's offset.
String apiDate(DateTime date) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
}

/// Parses an API day into a local midnight [DateTime].
DateTime parseApiDate(String value) {
  final parsed = DateTime.parse(value);
  return DateTime(parsed.year, parsed.month, parsed.day);
}
