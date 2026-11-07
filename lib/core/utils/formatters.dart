import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _decimal = NumberFormat.decimalPattern('id');

  static String currency(int amount) => _currency.format(amount);

  static String decimal(int value) => _decimal.format(value);

  static String amountInput(int? amount) {
    if (amount == null) return '';
    return _decimal.format(amount);
  }

  static String monthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'id').format(date);
  }

  static String monthShort(DateTime date) {
    return DateFormat('MMM', 'id').format(date);
  }

  static String dayNumber(DateTime date) {
    return DateFormat('d').format(date);
  }

  static String fullDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'id').format(date);
  }

  static String shortDate(DateTime date) {
    return DateFormat('d MMM yyyy', 'id').format(date);
  }

  static String isoDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String monthKey(DateTime date) {
    return DateFormat('yyyy-MM').format(date);
  }

  static String period(DateTime date) {
    return '${DateFormat('yyyy-MM').format(date)}-01';
  }

  static int? parseAmount(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  static String errorText(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return input;
    final parsed = int.tryParse(digits);
    return parsed == null ? input : _decimal.format(parsed);
  }

  static DateTime firstDayOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime addMonths(DateTime date, int delta) {
    final totalMonths = date.year * 12 + (date.month - 1) + delta;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    return DateTime(year, month, 1);
  }

  static bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  static DateTime defaultTransactionDate(DateTime month) {
    final now = DateTime.now();
    if (isSameMonth(now, month)) {
      return DateTime(now.year, now.month, now.day);
    }
    return DateTime(month.year, month.month, 1);
  }

  static int daysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }
}
