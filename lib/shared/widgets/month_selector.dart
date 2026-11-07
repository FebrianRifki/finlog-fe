import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Bulan sebelumnya',
          icon: const Icon(Icons.chevron_left),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 128),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.paperRaised,
            border: Border.all(color: AppColors.rule),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            Formatters.monthYear(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: 'Bulan berikutnya',
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
