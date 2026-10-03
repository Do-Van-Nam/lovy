import 'package:intl/intl.dart';

/// Date and number formats used throughout the design: dates read
/// `31.08.2026` and large counts group with dots (`1.024`).
abstract final class LovyFormat {
  static final DateFormat _dotted = DateFormat('dd.MM.yyyy');
  static final DateFormat _dayMonth = DateFormat('dd.MM');

  /// `31.08.2026`
  static String date(DateTime d) => _dotted.format(d);

  /// `31.08`
  static String dayMonth(DateTime d) => _dayMonth.format(d);

  /// `1.024` — dot-grouped, matching the Vietnamese convention in the design.
  static String count(int value) {
    final s = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${value < 0 ? '-' : ''}$buf';
  }

  /// The month header of the memories calendar, e.g. `tháng 9, 2026`.
  static String monthYear(DateTime d, String localeName) =>
      DateFormat('MMMM, yyyy', localeName).format(d);
}
