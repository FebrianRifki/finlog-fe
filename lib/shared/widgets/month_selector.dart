import 'package:flutter/material.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector(
      {super.key,
      required this.month,
      required this.onPrevious,
      required this.onNext});
  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Row(children: [
        IconButton(
            onPressed: onPrevious,
            tooltip: 'Bulan sebelumnya',
            icon: const Icon(Icons.chevron_left_rounded)),
        Expanded(
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.calendar_today_outlined,
              size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Flexible(
              child: Text(Formatters.monthYear(month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium)),
        ])),
        IconButton(
            onPressed: onNext,
            tooltip: 'Bulan berikutnya',
            icon: const Icon(Icons.chevron_right_rounded)),
      ]),
    ));
  }
}
