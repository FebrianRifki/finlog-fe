import 'package:flutter/material.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/shared/widgets/app_form_sheet.dart';
import 'transaction_form_sheet.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/confirm_dialog.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.onDelete,
    required this.onUpdate,
  });

  final TransactionModel transaction;
  final Future<void> Function(int id) onDelete;

  final Future<void> Function(int id, CreateTransactionPayload values) onUpdate;

  void _showDetails(BuildContext context) {
    showAppForm<bool>(
      context: context,
      title: 'Detail transaksi',
      description: Formatters.shortDate(transaction.date),
      builder: (_) => TransactionFormSheet(
        initial: transaction,
        month: transaction.date,
        allocations: const [],
        onSubmit: (values) => onUpdate(transaction.id, values),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus transaksi?',
      message:
          '"${transaction.name}" sebesar ${Formatters.currency(transaction.amount)} '
          'pada ${Formatters.shortDate(transaction.date)} akan dihapus. '
          'Tindakan ini tidak bisa dibatalkan.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await onDelete(transaction.id);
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

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isExpense = transaction.isExpense;
    final String allocationName = transaction.allocationName;
    final List<String> subtitle = <String>[
      Formatters.shortDate(transaction.date),
      if (allocationName.isNotEmpty) allocationName,
      if (transaction.items.isNotEmpty) '${transaction.items.length} rincian',
      if (transaction.description?.isNotEmpty == true) 'Ada catatan',
    ];

    return InkWell(
        onTap: () => _showDetails(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isExpense ? AppColors.dangerWash : AppColors.primaryWash,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isExpense
                      ? Icons.north_east_rounded
                      : Icons.south_west_rounded,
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
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: FittedBox(
                      alignment: Alignment.centerRight,
                      fit: BoxFit.scaleDown,
                      child: AmountText(
                        isExpense ? -transaction.amount : transaction.amount,
                        showPlus: !isExpense,
                        style: textTheme.titleSmall?.copyWith(
                          color:
                              isExpense ? AppColors.danger : AppColors.primary,
                        ),
                      ))),
              PopupMenuButton<String>(
                tooltip: 'Aksi transaksi',
                onSelected: (value) {
                  if (value == 'details') _showDetails(context);
                  if (value == 'delete') _confirmDelete(context);
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'details',
                    child: Text('Detail transaksi'),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Hapus transaksi'),
                  ),
                ],
              ),
            ],
          ),
        ));
  }
}
