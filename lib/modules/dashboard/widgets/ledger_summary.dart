import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/ledger_progress.dart';

class LedgerSummary extends StatelessWidget {
  const LedgerSummary({super.key, required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int unallocated = controller.unallocated;
    final int totalIncome = controller.totalIncome;
    final int recordedIncome = controller.totalRecordedIncome;
    final double ratio = controller.expenseRatio;
    final LedgerStatus status = ledgerStatusFor(ratio);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.paperRaised,
        border: Border.all(color: AppColors.rule),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Ringkasan catatan', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Angka dihitung dari pemasukan, target pos, dan transaksi '
            '${controller.monthLabel}.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 18),
          if (recordedIncome > 0) ...[
            _SummaryRow(label: 'Pemasukan awal', value: controller.income),
            const SizedBox(height: 10),
            _SummaryRow(label: 'Transaksi masuk', value: recordedIncome),
            const SizedBox(height: 10),
          ],
          _SummaryRow(label: 'Total pemasukan', value: totalIncome),
          const SizedBox(height: 10),
          _SummaryRow(
              label: 'Sudah dianggarkan', value: controller.totalAllocated),
          const SizedBox(height: 10),
          _SummaryRow(label: 'Pengeluaran', value: controller.totalExpense),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Belum dianggarkan',
            value: unallocated,
            emphasize: true,
            color: unallocated < 0 ? AppColors.danger : AppColors.ink,
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Saldo tersedia',
            value: controller.remaining,
            emphasize: true,
            color:
                controller.remaining < 0 ? AppColors.danger : AppColors.primary,
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Terpakai dari pemasukan',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              Text(
                totalIncome > 0 ? '${(ratio * 100).round()}%' : '—',
                style: textTheme.titleSmall?.copyWith(
                  color: ledgerStatusTextColor(status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LedgerProgress(
            ratio: totalIncome > 0 ? ratio : 0,
            semanticLabel:
                'Terpakai ${Formatters.currency(controller.totalExpense)} '
                'dari pemasukan ${Formatters.currency(totalIncome)}',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: <Widget>[
              _Count(label: 'Transaksi', value: controller.transactionCount),
              _Count(label: 'Pos', value: controller.allocationCount),
              _Count(label: 'Kategori', value: controller.categoryCount),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.color,
  });

  final String label;
  final int value;
  final bool emphasize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: AmountText(
                  value,
                  style:
                      (emphasize ? textTheme.titleMedium : textTheme.bodyMedium)
                          ?.copyWith(
                    color: color,
                    fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
                  ),
                ))),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$value',
          style: textTheme.titleSmall?.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}
