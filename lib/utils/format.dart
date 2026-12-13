import 'package:intl/intl.dart';

final _whole = NumberFormat('#,##0', 'fr_FR');
final _decimal = NumberFormat('#,##0.00', 'fr_FR');
final _day = DateFormat('EEEE d MMMM', 'fr_FR');
final _short = DateFormat('d MMM yyyy', 'fr_FR');
final _time = DateFormat('HH:mm', 'fr_FR');

/// Montants en dirhams, stockés en centimes : 8500 → « 85 DH »,
/// 1275 → « 12,75 DH ». Espace insécable avant « DH ».
String dirhams(int cents) => cents % 100 == 0
    ? '${_whole.format(cents ~/ 100)}\u00a0DH'
    : '${_decimal.format(cents / 100)}\u00a0DH';

/// 4.666 → « 4,7 »
String ratingText(double r) => r.toStringAsFixed(1).replaceAll('.', ',');

String timeOf(DateTime d) => _time.format(d);

String shortDate(DateTime d) => _short.format(d);

/// « Aujourd'hui », « Hier » ou « mardi 9 décembre ».
String relativeDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final that = DateTime(d.year, d.month, d.day);
  final diff = today.difference(that).inDays;
  if (diff == 0) return 'Aujourd’hui';
  if (diff == 1) return 'Hier';
  final s = _day.format(d);
  return s[0].toUpperCase() + s.substring(1);
}

String plural(int n, String one, String many) => '$n ${n > 1 ? many : one}';
