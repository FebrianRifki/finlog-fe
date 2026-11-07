import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';
import 'package:finlog_fe/shared/widgets/ledger_progress.dart';
import 'package:finlog_fe/shared/widgets/section_header.dart';

class AllocationsSection extends StatelessWidget {
  const AllocationsSection({
    super.key,
    required this.controller,
    required this.onOpenPlan,
  });

  final DashboardController controller;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Alokasi',
          subtitle: 'Pengeluaran terhadap target tiap pos.',
          trailing: TextButton(
            onPressed: onOpenPlan,
            child: const Text('Kelola'),
          ),
        ),
        const SizedBox(height: 14),
        if (controller.allocations.isEmpty)
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Belum ada alokasi',
            message:
                'Bagi pemasukan ke pos supaya batas pengeluaran tiap kategori jelas.',
            actionLabel: 'Buka Rencana',
            onAction: onOpenPlan,
          )
        else
          Column(
            children: <Widget>[
              for (var index = 0;
                  index < controller.allocations.length;
                  index++) ...<Widget>[
                _AllocationRow(
                  controller: controller,
                  allocation: controller.allocations[index],
                ),
                if (index != controller.allocations.length - 1)
                  const Divider(height: 1),
              ],
            ],
          ),
      ],
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.controller,
    required this.allocation,
  });

  final DashboardController controller;
  final BudgetAllocationModel allocation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final spent = controller.spentForAllocation(allocation.id);
    final remaining = controller.remainingForAllocation(allocation);
    final hasTarget = allocation.targetAmount > 0;
    final ratio = controller.ratioForAllocation(allocation);
    final status = ledgerStatusFor(ratio);

    final statusText = hasTarget
        ? remaining >= 0
            ? '${ledgerStatusLabel(status)}, sisa ${Formatters.currency(remaining)}'
            : '${ledgerStatusLabel(status)}, lewat ${Formatters.currency(-remaining)}'
        : 'Target belum diisi';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      allocation.itemName,
                      style: textTheme.titleSmall,
                    ),
                    if (allocation.categoryName.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        allocation.categoryName,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    AmountText(spent, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      'dari ${Formatters.currency(allocation.targetAmount)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LedgerProgress(
            ratio: ratio,
            semanticLabel: hasTarget
                ? 'Terpakai ${Formatters.currency(spent)} dari target ${Formatters.currency(allocation.targetAmount)}'
                : 'Target belum diisi',
          ),
          const SizedBox(height: 6),
          Text(
            statusText,
            style: textTheme.bodySmall?.copyWith(
              color: hasTarget
                  ? ledgerStatusTextColor(status)
                  : AppColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
