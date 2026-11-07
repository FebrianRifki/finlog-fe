import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import 'package:finlog_fe/core/utils/formatters.dart';

class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    this.style,
    this.showPlus = false,
  });

  final int amount;
  final TextStyle? style;
  final bool showPlus;

  @override
  Widget build(BuildContext context) {
    final formatted = Formatters.currency(amount);
    final text = showPlus && amount > 0 ? '+$formatted' : formatted;

    return Text(
      text,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: (style ?? Theme.of(context).textTheme.bodyLarge)?.copyWith(
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }
}
