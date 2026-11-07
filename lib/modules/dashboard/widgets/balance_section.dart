import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/ledger_progress.dart';

class BalanceSection extends StatelessWidget {
  const BalanceSection({
    super.key,
    required this.controller,
    required this.onAddTransaction,
    required this.onEditBudget,
    required this.onOpenPlan,
  });

  final DashboardController controller;
  final VoidCallback onAddTransaction;
  final VoidCallback onEditBudget;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final remaining = controller.remaining;
    final ratio = controller.expenseRatio;
    final status = ledgerStatusFor(ratio);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Sisa pemasukan bulan ini',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AmountText(
            remaining,
            style: textTheme.displayLarge?.copyWith(
              color: remaining < 0 ? AppColors.danger : AppColors.ink,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 28,
          runSpacing: 12,
          children: <Widget>[
            _Fact(label: 'Pemasukan', value: controller.income),
            _Fact(label: 'Pengeluaran', value: controller.totalExpense),
            _Fact(label: 'Dialokasikan', value: controller.totalAllocated),
          ],
        ),
        const SizedBox(height: 22),
        _ExpenseProgress(
          ratio: ratio,
          status: status,
          totalExpense: controller.totalExpense,
          income: controller.income,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton.icon(
              onPressed: onAddTransaction,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Catat transaksi'),
            ),
            OutlinedButton(
              onPressed: onEditBudget,
              child: const Text('Atur pemasukan'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _AllocationNotice(controller: controller, onOpenPlan: onOpenPlan),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 2),
        AmountText(value, style: textTheme.titleSmall),
      ],
    );
  }
}

class _ExpenseProgress extends StatelessWidget {
  const _ExpenseProgress({
    required this.ratio,
    required this.status,
    required this.totalExpense,
    required this.income,
  });

  final double ratio;
  final LedgerStatus status;
  final int totalExpense;
  final int income;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = (ratio * 100).round();
    final over = totalExpense - income;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Terpakai dari pemasukan',
                style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
            ),
            Text('$percent%', style: textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 8),
        LedgerProgress(
          ratio: ratio,
          semanticLabel:
              'Terpakai ${Formatters.currency(totalExpense)} dari pemasukan ${Formatters.currency(income)}',
        ),
        if (over > 0) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Pengeluaran melewati pemasukan sebesar ${Formatters.currency(over)}.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

class _AllocationNotice extends StatelessWidget {
  const _AllocationNotice({
    required this.controller,
    required this.onOpenPlan,
  });

  final DashboardController controller;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final unallocated = controller.unallocated;

    if (controller.totalAllocated == 0) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: <Widget>[
          Text(
            'Pemasukan belum dibagi ke pos.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.accentText),
          ),
          TextButton(
            onPressed: onOpenPlan,
            child: const Text('Buka Rencana'),
          ),
        ],
      );
    }

    if (unallocated > 0) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: <Widget>[
          Text(
            'Belum dialokasikan ${Formatters.currency(unallocated)}.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.accentText),
          ),
          TextButton(
            onPressed: onOpenPlan,
            child: const Text('Bagi ke pos'),
          ),
        ],
      );
    }

    if (unallocated < 0) {
      return Text(
        'Alokasi melebihi pemasukan sebesar ${Formatters.currency(-unallocated)}.',
        style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
      );
    }

    return Text(
      'Semua pemasukan sudah dialokasikan.',
      style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
    );
  }
}
