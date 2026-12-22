import 'package:flutter/material.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transaction_row.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({super.key, required this.controller});

  final DashboardController controller;

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  List<TransactionModel> _history = [];
  DateTime? _month;
  bool _loading = true;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await widget.controller.fetchTransactionHistory();
      if (!mounted) return;
      _history = rows;
      _error = null;
    } on ApiException catch (error) {
      _error = error.displayMessage;
    } catch (_) {
      _error = 'Periksa koneksi dan coba lagi.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _reload() {
    setState(() => _loading = true);
    _load();
  }

  Future<void> _delete(int id) async {
    setState(() => _deleting = true);
    try {
      await widget.controller.deleteTransaction(id);
      _history.removeWhere((row) => row.id == id);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat transaksi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang riwayat',
            onPressed: _loading || _deleting ? null : _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AbsorbPointer(
                absorbing: _deleting,
                child: _content(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (_loading) return const CircularProgressIndicator();
    if (_error != null) {
      return EmptyState(
        title: 'Riwayat gagal dimuat',
        message: _error!,
        icon: Icons.cloud_off_outlined,
        actionLabel: 'Coba lagi',
        onAction: _reload,
      );
    }
    if (_history.isEmpty) {
      return const EmptyState(
        title: 'Belum ada transaksi',
        message: 'Transaksi yang kamu catat akan muncul di sini.',
        icon: Icons.receipt_long_outlined,
      );
    }

    final months = {
      for (final row in _history) Formatters.firstDayOfMonth(row.date),
    };
    final selected = months.contains(_month) ? _month : null;
    final rows = selected == null
        ? _history
        : _history
            .where((row) => Formatters.isSameMonth(row.date, selected))
            .toList();
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DateTime?>(
                  isExpanded: true,
                  value: selected,
                  style: text.titleSmall,
                  items: [
                    const DropdownMenuItem(child: Text('Semua bulan')),
                    for (final month in months)
                      DropdownMenuItem(
                        value: month,
                        child: Text(Formatters.monthYear(month)),
                      ),
                  ],
                  onChanged: (month) => setState(() => _month = month),
                ),
              ),
            ),
            const SizedBox(width: 24),
            Text('${rows.length} transaksi', style: text.bodySmall),
          ],
        ),
        if (_deleting) const LinearProgressIndicator(),
        Expanded(
          child: ListView.builder(
            key: ValueKey(selected),
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final first = index == 0 ||
                  !Formatters.isSameMonth(rows[index - 1].date, row.date);
              final last = index == rows.length - 1 ||
                  !Formatters.isSameMonth(rows[index + 1].date, row.date);
              const corner = Radius.circular(18);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (first && selected == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 10),
                      child: Text(Formatters.monthYear(row.date),
                          style: text.titleMedium),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.paperRaised,
                      borderRadius: BorderRadius.vertical(
                        top: first ? corner : Radius.zero,
                        bottom: last ? corner : Radius.zero,
                      ),
                    ),
                    child: Column(
                      children: [
                        TransactionRow(
                          key: ValueKey(row.id),
                          transaction: row,
                          onUpdate: (id, values) async {
                            await widget.controller.updateDetails(id, values);
                            if (mounted) _reload();
                          },
                          onDelete: _delete,
                        ),
                        if (!last) const Divider(indent: 16, endIndent: 16),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
