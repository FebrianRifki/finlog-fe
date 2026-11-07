import 'package:get/get.dart';

import 'package:finlog_fe/core/utils/formatters.dart';

class PeriodStore extends GetxService {
  final Rx<DateTime> selectedMonth =
      Rx<DateTime>(Formatters.firstDayOfMonth(DateTime.now()));

  DateTime get month => selectedMonth.value;
  String get period => Formatters.period(month);
  String get monthKey => Formatters.monthKey(month);

  void previous() {
    selectedMonth.value = Formatters.addMonths(month, -1);
  }

  void next() {
    selectedMonth.value = Formatters.addMonths(month, 1);
  }

  void setMonth(DateTime value) {
    selectedMonth.value = DateTime(value.year, value.month, 1);
  }

  void resetToCurrentMonth() {
    selectedMonth.value = Formatters.firstDayOfMonth(DateTime.now());
  }
}
