import 'package:flutter/material.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/budget_card.dart';

class BalanceSection extends StatelessWidget {
  const BalanceSection(
      {super.key,
      required this.controller,
      required this.onAddTransaction,
      required this.onEditBudget});

  final DashboardController controller;
  final VoidCallback onAddTransaction;
  final VoidCallback onEditBudget;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final remaining = controller.remaining;
    final totalIncome = controller.totalIncome;
    final showBalance =
        controller.hasBudget || totalIncome > 0 || remaining != 0;
    final ratio = controller.expenseRatio;
    final progressLabel = remaining < 0
        ? 'Melebihi pemasukan ${Formatters.currency(-remaining)}'
        : totalIncome == 0
            ? 'Belum ada pemasukan'
            : '${(ratio * 100).round()}% dari pemasukan terpakai';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BudgetCard(
          label: showBalance
              ? 'Saldo tersedia'
              : 'Anggaran ${controller.monthLabel}',
          value: showBalance ? remaining : null,
          onEdit: onEditBudget,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                    child: _Fact(
                        label: 'Total pemasukan',
                        value: totalIncome,
                        income: true)),
                const SizedBox(width: 16),
                Expanded(
                    child: _Fact(
                        label: 'Pengeluaran', value: controller.totalExpense)),
              ]),
              if (controller.summary case final s?) ...[
                const SizedBox(height: 12),
                for (final line in [
                  ('Saldo awal', s.opening),
                  ('Setoran', s.deposits),
                  ('Penarikan', s.withdrawals)
                ])
                  if (line.$2 != 0)
                    Text('${line.$1}  ${Formatters.currency(line.$2)}',
                        style:
                            text.bodySmall?.copyWith(color: BudgetCard.muted)),
              ],
              const SizedBox(height: 18),
              if (totalIncome > 0)
                LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(6),
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 7,
                  color: ratio >= .8 ? BudgetCard.peach : BudgetCard.mint,
                  backgroundColor: Colors.white.withValues(alpha: .18),
                  semanticsLabel: 'Pemasukan terpakai',
                ),
              const SizedBox(height: 8),
              Text(progressLabel,
                  style: text.bodySmall?.copyWith(
                    color: remaining < 0 ? BudgetCard.peach : BudgetCard.muted,
                  )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
            icon: const Icon(Icons.add_rounded, size: 22),
            onPressed: onAddTransaction,
            label: const Text('Catat transaksi')),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.income = false});
  final String label;
  final int value;
  final bool income;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(income ? Icons.south_west_rounded : Icons.north_east_rounded,
            size: 16, color: income ? BudgetCard.mint : BudgetCard.peach),
        const SizedBox(width: 5),
        Flexible(
            child: Text(label,
                style: text.bodySmall?.copyWith(color: BudgetCard.muted))),
      ]),
      const SizedBox(height: 5),
      FittedBox(
          fit: BoxFit.scaleDown,
          child: AmountText(value,
              style: text.titleMedium?.copyWith(color: Colors.white))),
    ]);
  }
}
