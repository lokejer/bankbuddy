// shared formatting so every screen prints money and dates the same way

const _shortMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// a true minus sign has the same width as a digit, a hyphen does not
const minusSign = '−';

String formatMoney(double value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '\$$whole.${parts[1]}';
}

String formatSignedMoney(double value) => value < 0 ? '$minusSign${formatMoney(value)}' : formatMoney(value);

// chart axis labels only need whole dollars
String formatAxisMoney(double value) => formatMoney(value.roundToDouble()).replaceFirst('.00', '');

int _monthIndex(String yyyyMm) => int.parse(yyyyMm.split('-')[1]) - 1;

String monthShort(String yyyyMm) => _shortMonths[_monthIndex(yyyyMm)];

String monthLong(String yyyyMm) => _longMonths[_monthIndex(yyyyMm)];

String monthYear(String yyyyMm) => '${monthLong(yyyyMm)} ${yyyyMm.split('-')[0]}';

String formatDayShort(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_shortMonths[d.month - 1]}';

String formatDayTooltip(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day} ${_shortMonths[d.month - 1]}';

String formatDayAxis(DateTime d) => '${d.day} ${_shortMonths[d.month - 1]}';

// utc dates avoid daylight saving shifts when adding whole days
DateTime parseDay(String text) {
  final parts = text.substring(0, 10).split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}
