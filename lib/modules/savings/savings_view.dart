import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/savings.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:finlog_fe/shared/widgets/confirm_dialog.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';
import 'saving_forms.dart';

class SavingsView extends StatefulWidget {
  const SavingsView({super.key, this.id});
  final int? id;
  @override
  State<SavingsView> createState() => _SavingsViewState();
}

class _SavingsViewState extends State<SavingsView> {
  final api = Get.find<SavingsApi>();
  List<SavingGoal> goals = [];
  List<SavingMovement> history = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      if (widget.id == null) {
        goals = await api.goals();
      } else {
        goals = [await api.goal(widget.id!)];
        history = await api.history(widget.id!);
      }
    } catch (e) {
      error = savingsError(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> edit({SavingGoal? goal, String? action, int? reverse}) async {
    if (await savingForm(context,
        goal: goal, action: action, reverse: reverse)) {
      await load();
    }
  }

  Future<void> select(SavingGoal g, String action) async {
    if (action == 'edit') return edit(goal: g);
    final label = {
      'archive': 'Arsipkan',
      'restore': 'Aktifkan',
      'delete': 'Hapus'
    }[action]!;
    if (!await showConfirmDialog(context,
        title: '$label tabungan?',
        message: action == 'delete'
            ? 'Hanya tabungan kosong tanpa riwayat yang bisa dihapus.'
            : '$label ${g.name}? Riwayat tetap tersimpan.',
        confirmLabel: label,
        destructive: action == 'delete')) {
      return;
    }
    try {
      await api.action(g.id, action);
      if (!mounted) return;
      if (widget.id != null && action == 'delete') {
        Navigator.pop(context);
        return;
      }
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(savingsError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = goals.where((g) => !g.archived);
    final total = active.fold<int>(0, (a, g) => a + g.balance);
    final reversed = history.map((m) => m.reversal).toSet();
    final styles = Theme.of(context).textTheme;
    return Scaffold(
        appBar: AppBar(
            title: Text(widget.id == null ? 'Tabungan' : 'Detail tabungan'),
            actions: [
              IconButton(
                  onPressed: loading ? null : load,
                  tooltip: 'Muat ulang',
                  icon: const Icon(Icons.refresh)),
              if (widget.id == null)
                IconButton(
                    tooltip: 'Tambah tabungan',
                    onPressed: loading ? null : () => edit(),
                    icon: const Icon(Icons.add))
            ]),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: RefreshIndicator(
                        onRefresh: load,
                        child: ListView(
                            padding: const EdgeInsets.all(18),
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              if (error != null)
                                EmptyState(
                                    icon: Icons.cloud_off,
                                    title: 'Tabungan belum dimuat',
                                    message: error!,
                                    actionLabel: 'Coba lagi',
                                    onAction: load)
                              else ...[
                                if (widget.id == null) ...[
                                  Container(
                                      decoration: BoxDecoration(
                                          color: AppColors.primaryStrong,
                                          borderRadius:
                                              BorderRadius.circular(22)),
                                      padding: const EdgeInsets.all(22),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text('Total tabungan',
                                                style: TextStyle(
                                                    color:
                                                        AppColors.primaryWash)),
                                            const SizedBox(height: 8),
                                            FittedBox(
                                                child: Text(
                                                    Formatters.currency(total),
                                                    style: styles.headlineLarge
                                                        ?.copyWith(
                                                            color:
                                                                Colors.white))),
                                            const SizedBox(height: 12),
                                            Text(
                                                '${active.length} target aktif • Semua bulan',
                                                style: const TextStyle(
                                                    color:
                                                        AppColors.primaryWash))
                                          ])),
                                  const SizedBox(height: 16),
                                  if (goals.isEmpty)
                                    const Text(
                                        'Tentukan tujuan pertamamu. Saldo baru berubah saat kamu menyetor atau menarik uang.'),
                                ],
                                for (final g in active) card(g),
                                if (widget.id == null) ...[
                                  FilledButton.icon(
                                      onPressed: () => edit(),
                                      icon: const Icon(Icons.add),
                                      label: const Text('Tambah tabungan')),
                                  if (goals.any((g) => g.archived))
                                    ExpansionTile(
                                        title: const Text('Arsip'),
                                        children: [
                                          for (final g
                                              in goals.where((g) => g.archived))
                                            card(g)
                                        ])
                                ] else ...[
                                  if (goals.first.archived) card(goals.first),
                                  Text('Riwayat tabungan',
                                      style: styles.titleLarge),
                                  if (history.isEmpty)
                                    const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 18),
                                        child: Text('Belum ada setoran.')),
                                  for (final row in history)
                                    ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                            '${row.deposit ? '+' : '−'} ${Formatters.currency(row.amount)}',
                                            style: styles.titleMedium),
                                        subtitle: Text([
                                          row.label,
                                          Formatters.shortDate(row.date),
                                          if (row.note != null) row.note!,
                                          if (reversed.contains(row.id))
                                            'Dikoreksi'
                                        ].join(' · ')),
                                        trailing: row.reversal != null ||
                                                reversed.contains(row.id) ||
                                                goals.first.archived
                                            ? null
                                            : IconButton(
                                                tooltip: 'Koreksi transaksi',
                                                icon: const Icon(Icons.undo),
                                                onPressed: () => edit(
                                                    goal: goals.first,
                                                    action:
                                                        'transactions/${row.id}/reverse',
                                                    reverse: row.id)))
                                ]
                              ]
                            ])))));
  }

  Widget card(SavingGoal g) {
    final ratio = g.target > 0 ? g.balance / g.target : 0.0;
    final style = Theme.of(context).textTheme;
    return Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 0,
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: widget.id != null
                ? null
                : () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SavingsView(id: g.id)));
                    await load();
                  },
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 10, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Expanded(child: Text(g.name, style: style.titleLarge)),
                        PopupMenuButton<String>(
                            onSelected: (a) => select(g, a),
                            itemBuilder: (_) => [
                                  const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Ubah target')),
                                  PopupMenuItem(
                                      value: g.archived ? 'restore' : 'archive',
                                      child: Text(g.archived
                                          ? 'Aktifkan kembali'
                                          : 'Arsipkan')),
                                  if (g.balance == 0)
                                    const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus tabungan'))
                                ])
                      ]),
                      if (g.note != null) Text(g.note!),
                      Text(
                          '${Formatters.currency(g.balance)} dari ${Formatters.currency(g.target)}',
                          style: style.titleSmall),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 7,
                          borderRadius: BorderRadius.circular(6),
                          backgroundColor: AppColors.primaryWash),
                      const SizedBox(height: 8),
                      Text(
                          ratio >= 1
                              ? 'Target tercapai'
                              : '${(ratio * 100).toStringAsFixed(1).replaceAll('.', ',')}% • Kurang ${Formatters.currency(g.target - g.balance)}',
                          style: style.bodySmall),
                      if (g.date != null)
                        Text(
                            'Target ${Formatters.shortDate(DateTime.parse(g.date!))}',
                            style: style.bodySmall),
                      if (!g.archived) ...[
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(
                              child: FilledButton(
                                  onPressed: () =>
                                      edit(goal: g, action: 'deposit'),
                                  child: const Text('Setor'))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: OutlinedButton(
                                  onPressed: g.balance == 0
                                      ? null
                                      : () => edit(goal: g, action: 'withdraw'),
                                  child: const Text('Tarik')))
                        ])
                      ]
                    ]))));
  }
}
