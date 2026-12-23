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
          title: 'Anggaran bulan ini',
          subtitle: controller.allocations.isEmpty
              ? null
              : controller.unallocated < 0
                  ? 'Melebihi anggaran ${Formatters.currency(-controller.unallocated)}'
                  : controller.unallocated > 0
                      ? '${Formatters.currency(controller.unallocated)} belum dibagi'
                      : 'Seluruh anggaran sudah dibagi',
          trailing: controller.allocations.isEmpty
              ? null
              : TextButton(
                  onPressed: onOpenPlan,
                  child: const Text('Kelola'),
                ),
        ),
        const SizedBox(height: 10),
        if (controller.allocations.isEmpty)
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Belum ada anggaran',
            message:
                'Bagi pemasukan ke pos supaya batas pengeluaran tiap kategori jelas.',
            actionLabel: 'Buka Anggaran',
            onAction: onOpenPlan,
          )
        else
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                  color: AppColors.paperRaised,
                  borderRadius: BorderRadius.circular(20)),
              child: Column(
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
              )),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AmountText(spent, style: textTheme.titleSmall)),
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
            ratio: hasTarget ? ratio : 0,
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
