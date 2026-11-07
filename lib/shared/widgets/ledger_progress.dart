import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';

enum LedgerStatus { onTrack, nearLimit, over }

LedgerStatus ledgerStatusFor(double ratio) {
  if (ratio > 1) return LedgerStatus.over;
  if (ratio >= 0.8) return LedgerStatus.nearLimit;
  return LedgerStatus.onTrack;
}

String ledgerStatusLabel(LedgerStatus status) {
  switch (status) {
    case LedgerStatus.over:
      return 'Melewati batas';
    case LedgerStatus.nearLimit:
      return 'Mendekati batas';
    case LedgerStatus.onTrack:
      return 'Sesuai rencana';
  }
}

Color ledgerStatusColor(LedgerStatus status) {
  switch (status) {
    case LedgerStatus.over:
      return AppColors.danger;
    case LedgerStatus.nearLimit:
      return AppColors.accentBar;
    case LedgerStatus.onTrack:
      return AppColors.primary;
  }
}

Color ledgerStatusTextColor(LedgerStatus status) {
  switch (status) {
    case LedgerStatus.over:
      return AppColors.danger;
    case LedgerStatus.nearLimit:
      return AppColors.accentText;
    case LedgerStatus.onTrack:
      return AppColors.primary;
  }
}

class LedgerProgress extends StatelessWidget {
  const LedgerProgress({
    super.key,
    required this.ratio,
    this.semanticLabel,
  });

  final double ratio;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final status = ledgerStatusFor(ratio);
    final color = ledgerStatusColor(status);

    return Semantics(
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: ratio.clamp(0.0, 1.0),
          minHeight: 6,
          backgroundColor: AppColors.rule,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}
