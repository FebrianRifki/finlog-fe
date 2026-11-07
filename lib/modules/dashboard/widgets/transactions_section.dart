import 'package:flutter/material.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/confirm_dialog.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Transaksi',
          subtitle: 'Catatan terbaru pada periode ini.',
          trailing: TextButton(
            onPressed: onAdd,
            child: const Text('Catat'),
          ),
        ),
        const SizedBox(height: 14),
        if (rows.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada transaksi',
            message:
                'Catat pengeluaran atau pemasukan pertama supaya sisa uang '
                'terhitung dari kejadian nyata.',
            actionLabel: 'Catat transaksi',
            onAction: onAdd,
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.paperRaised,
              border: Border.all(color: AppColors.rule),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                for (int index = 0; index < rows.length; index++) ...<Widget>[
                  _TransactionRow(
                    transaction: rows[index],
                    onDelete: () => _confirmDelete(context, rows[index]),
                  ),
                  if (index != rows.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message:
          '"${transaction.name}" akan dihapus dari catatan. Tindakan ini tidak '
          'bisa dibatalkan dari aplikasi.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed) return;

    try {
      await controller.deleteTransaction(transaction.id);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.displayMessage)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi gagal dihapus. Coba lagi.')),
      );
    }
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isExpense = transaction.isExpense;
    final String allocationName = transaction.allocationName;
    final List<String> subtitle = <String>[
      Formatters.shortDate(transaction.date),
      if (allocationName.isNotEmpty) allocationName,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isExpense ? AppColors.dangerWash : AppColors.primaryWash,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              isExpense
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 16,
              color: isExpense ? AppColors.danger : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  transaction.name,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle.join(' · '),
                  style:
                      textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AmountText(
            isExpense ? -transaction.amount : transaction.amount,
            showPlus: !isExpense,
            style: textTheme.titleSmall?.copyWith(
              color: isExpense ? AppColors.danger : AppColors.primary,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi transaksi',
            onSelected: (value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'delete',
                child: Text('Hapus transaksi'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
