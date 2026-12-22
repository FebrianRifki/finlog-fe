import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/transaction_history_view.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transaction_row.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';
import 'package:finlog_fe/shared/widgets/section_header.dart';

class TransactionsSection extends StatelessWidget {
  const TransactionsSection({
    super.key,
    required this.controller,
    required this.onAdd,
  });

  final DashboardController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final List<TransactionModel> rows = controller.recentTransactions;

    void openHistory() {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => TransactionHistoryView(controller: controller),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Transaksi terbaru',
          subtitle: controller.transactionCount > rows.length
              ? '${rows.length} dari ${controller.transactionCount} transaksi'
              : null,
          trailing: rows.isEmpty
              ? null
              : TextButton(
                  onPressed: onAdd,
                  child: const Text('Catat'),
                ),
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada transaksi bulan ini',
            message: 'Kamu masih bisa melihat riwayat bulan lain.',
            actionLabel: 'Tampilkan semua',
            onAction: openHistory,
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.paperRaised,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: <Widget>[
                for (int index = 0; index < rows.length; index++) ...<Widget>[
                  TransactionRow(
                    key: ValueKey(rows[index].id),
                    transaction: rows[index],
                    onUpdate: controller.updateDetails,
                    onDelete: controller.deleteTransaction,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                ],
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: openHistory,
                    icon: const Icon(Icons.history_rounded, size: 19),
                    label: const Text('Tampilkan semua'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
