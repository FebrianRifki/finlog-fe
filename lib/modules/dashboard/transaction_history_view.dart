import 'package:get/get.dart';
import 'package:finlog_fe/data/models/savings.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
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
  List<SavingMovement> _movements = [];
  String search = '', type = '', category = '', item = '';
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
      if (Get.isRegistered<SavingsApi>()) {
        _movements = await Get.find<SavingsApi>().history();
        if (!mounted) return;
      }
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
    if (_history.isEmpty && _movements.isEmpty) {
      return const EmptyState(
        title: 'Belum ada transaksi',
        message: 'Transaksi yang kamu catat akan muncul di sini.',
        icon: Icons.receipt_long_outlined,
      );
    }

    final entries = [
      for (final t in _history) _Entry(t, null),
      for (final m in _movements) _Entry(null, m)
    ]..sort((a, b) => b.date.compareTo(a.date) != 0
        ? b.date.compareTo(a.date)
        : b.id.compareTo(a.id));
    final months = {
      for (final row in entries) Formatters.firstDayOfMonth(row.date)
    };
    final selected = months.contains(_month) ? _month : null;
    final categories = {
      for (final e in entries)
        if (e.category.isNotEmpty) e.category
    };
    final items = {
      for (final e in entries)
        if (e.item.isNotEmpty) e.item
    };
    final rows = entries
        .where((e) =>
            (selected == null || Formatters.isSameMonth(e.date, selected)) &&
            (type.isEmpty || e.type == type) &&
            (!categories.contains(category) || e.category == category) &&
            (!items.contains(item) || e.item == item) &&
            e.keywords.toLowerCase().contains(search.trim().toLowerCase()))
        .toList();
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(children: [
          Expanded(
              child: TextField(
                  decoration: const InputDecoration(
                      hintText: 'Cari transaksi',
                      prefixIcon: Icon(Icons.search)),
                  onChanged: (v) => setState(() => search = v))),
          PopupMenuButton<(String, String)>(
              tooltip: 'Filter transaksi',
              icon: Icon(Icons.tune,
                  color: type.isEmpty && category.isEmpty && item.isEmpty
                      ? null
                      : AppColors.primary),
              onSelected: (choice) => setState(() {
                    type = choice.$1 == 'type' ? choice.$2 : '';
                    category = choice.$1 == 'category' ? choice.$2 : '';
                    item = choice.$1 == 'item' ? choice.$2 : '';
                  }),
              itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: ('', ''), child: Text('Semua jenis')),
                    for (final t in ['Pemasukan', 'Pengeluaran', 'Tabungan'])
                      PopupMenuItem(value: ('type', t), child: Text(t)),
                    for (final c in categories)
                      PopupMenuItem(
                          value: ('category', c), child: Text('Kategori • $c')),
                    for (final i in items)
                      PopupMenuItem(
                          value: ('item', i), child: Text('Pos • $i')),
                  ])
        ]),
        if (type.isNotEmpty || category.isNotEmpty || item.isNotEmpty)
          InputChip(
              label: Text('$type$category$item'),
              onDeleted: () => setState(() {
                    type = category = item = '';
                  })),
        if (rows.isEmpty) const Text('Tidak ada transaksi yang cocok.'),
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
                        if (row.movement case final m?)
                          ListTile(
                              leading: const Icon(Icons.savings_outlined),
                              title: Text(m.name),
                              subtitle: Text(
                                  '${m.label} • ${Formatters.shortDate(m.date)}'),
                              trailing: Text(Formatters.currency(m.amount)))
                        else
                          TransactionRow(
                            key: ValueKey(row.id),
                            transaction: row.tx!,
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

class _Entry {
  const _Entry(this.tx, this.movement);
  final TransactionModel? tx;
  final SavingMovement? movement;
  int get id => tx?.id ?? movement!.id;
  DateTime get date => tx?.date ?? movement!.date;
  String get category => tx?.budgetAllocation?.categoryName ?? '';
  String get item => tx?.allocationName ?? '';
  String get type => tx == null
      ? 'Tabungan'
      : tx!.isIncome
          ? 'Pemasukan'
          : 'Pengeluaran';
  String get keywords => [
        tx?.name,
        tx?.description,
        movement?.name,
        movement?.note,
        movement?.label,
        category,
        item,
        type
      ].whereType<String>().join(' ');
}
