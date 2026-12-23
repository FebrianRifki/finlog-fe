import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/savings.dart';
import 'package:finlog_fe/data/repositories/savings_api.dart';
import 'package:finlog_fe/shared/widgets/app_form_sheet.dart';
import 'package:finlog_fe/shared/widgets/thousands_input_formatter.dart';

String savingsError(Object e) {
  if (e is ApiException) {
    if (e.statusCode == 404) return 'Fitur tabungan belum tersedia di server.';
    if (e.errors.isNotEmpty && e.errors.values.first.isNotEmpty) {
      return e.errors.values.first.first;
    }
    return e.displayMessage;
  }
  return 'Data tabungan gagal dimuat. Coba lagi.';
}

Future<bool> savingForm(BuildContext context,
    {SavingGoal? goal,
    BudgetAllocationModel? allocation,
    String? action,
    int? reverse}) async {
  final api = Get.find<SavingsApi>();
  var goals = <SavingGoal>[];
  if (allocation != null) {
    try {
      goals = (await api.goals()).where((g) => !g.archived).toList();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(savingsError(e))));
      }
      return false;
    }
  }
  if (!context.mounted) return false;
  final title = allocation != null
      ? 'Pindahkan ke Tabungan'
      : reverse != null
          ? 'Koreksi transaksi'
          : action == 'deposit'
              ? 'Setor tabungan'
              : action == 'withdraw'
                  ? 'Tarik tabungan'
                  : goal == null
                      ? 'Tambah tabungan'
                      : 'Ubah target';
  return await showAppForm<bool>(
          context: context,
          title: title,
          description: allocation != null
              ? 'Anggaran ${allocation.itemName} bulan ini akan dikeluarkan dari perhitungan. Pos dan riwayat tetap ada. Saldo tidak berubah.'
              : action != null
                  ? 'Tabungan ${goal!.name} • ${Formatters.currency(goal.balance)}'
                  : null,
          builder: (_) => _SavingForm(
              goal: goal,
              allocation: allocation,
              action: action,
              reverse: reverse,
              goals: goals)) ??
      false;
}

class _SavingForm extends StatefulWidget {
  const _SavingForm(
      {this.goal,
      this.allocation,
      this.action,
      this.reverse,
      required this.goals});
  final SavingGoal? goal;
  final BudgetAllocationModel? allocation;
  final String? action;
  final int? reverse;
  final List<SavingGoal> goals;
  @override
  State<_SavingForm> createState() => _SavingFormState();
}

class _SavingFormState extends State<_SavingForm> {
  final api = Get.find<SavingsApi>();
  final key = GlobalKey<FormState>();
  late final name = TextEditingController(
      text: widget.goal?.name ?? widget.allocation?.itemName);
  late final note = TextEditingController(
      text: widget.action == null ? widget.goal?.note : null);
  late final amount = TextEditingController(
      text: widget.action == null
          ? Formatters.amountInput(
              widget.goal?.target ?? widget.allocation?.targetAmount)
          : '');
  late DateTime? date = DateTime.tryParse(widget.goal?.date ?? '');
  int linked = 0;
  bool busy = false;
  String? error;
  String requestId = SavingsApi.requestKey();
  @override
  void dispose() {
    name.dispose();
    note.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !key.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    final value = Formatters.parseAmount(amount.text);
    final description = note.text.trim().isEmpty ? null : note.text.trim();
    try {
      if (widget.action != null) {
        await api.action(widget.goal!.id, widget.action!, data: {
          'idempotency_key': requestId,
          if (widget.reverse == null) 'amount': value,
          'description': description
        });
      } else {
        await api.save(
            linked != 0
                ? {'saving_goal_id': linked}
                : {
                    'name': name.text.trim(),
                    'target_amount': value,
                    'target_date':
                        date == null ? null : Formatters.isoDate(date!),
                    'description': description
                  },
            id: widget.goal?.id,
            allocation: widget.allocation?.id);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = savingsError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGoal = widget.action == null;
    return PopScope(
        canPop: !busy,
        child: AbsorbPointer(
            absorbing: busy,
            child: Form(
                key: key,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.goals.isNotEmpty) ...[
                        DropdownButtonFormField<int>(
                            initialValue: 0,
                            isExpanded: true,
                            decoration:
                                const InputDecoration(labelText: 'Tujuan'),
                            items: [
                              const DropdownMenuItem(
                                  value: 0, child: Text('Buat tabungan baru')),
                              for (final g in widget.goals)
                                DropdownMenuItem(
                                    value: g.id,
                                    child: Text(g.name,
                                        overflow: TextOverflow.ellipsis))
                            ],
                            onChanged: (v) => setState(() => linked = v ?? 0)),
                        const SizedBox(height: 16)
                      ],
                      if (linked != 0)
                        const Text(
                            'Target dan saldo tabungan yang dipilih tetap sama.')
                      else ...[
                        if (widget.allocation != null)
                          const Padding(
                              padding: EdgeInsets.only(bottom: 12),
                              child: Text('Tabungan baru dimulai dari Rp 0.')),
                        if (isGoal) ...[
                          TextFormField(
                              controller: name,
                              decoration: const InputDecoration(
                                  labelText: 'Nama tabungan'),
                              validator: (v) => v!.trim().isEmpty
                                  ? 'Isi nama tabungan'
                                  : null),
                          const SizedBox(height: 16)
                        ],
                        if (widget.reverse == null)
                          TextFormField(
                              controller: amount,
                              keyboardType: TextInputType.number,
                              inputFormatters: [ThousandsInputFormatter()],
                              decoration: InputDecoration(
                                  labelText: isGoal ? 'Target dana' : 'Nominal',
                                  prefixText: 'Rp '),
                              validator: (v) =>
                                  (Formatters.parseAmount(v!) ?? 0) > 0
                                      ? null
                                      : 'Masukkan nominal di atas nol',
                              onChanged: (_) =>
                                  requestId = SavingsApi.requestKey())
                        else
                          const Text(
                              'Buat transaksi kebalikan hari ini. Catatan asli tetap tersimpan.'),
                        if (isGoal)
                          ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading:
                                  const Icon(Icons.calendar_month_outlined),
                              title: Text(date == null
                                  ? 'Tanggal target (opsional)'
                                  : Formatters.fullDate(date!)),
                              trailing: date == null
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () =>
                                          setState(() => date = null)),
                              onTap: () async {
                                final d = await showDatePicker(
                                    context: context,
                                    initialDate: date ?? DateTime.now(),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime(2200));
                                if (d != null && mounted) {
                                  setState(() => date = d);
                                }
                              }),
                        const SizedBox(height: 12),
                        TextFormField(
                            controller: note,
                            decoration: const InputDecoration(
                                labelText: 'Catatan (opsional)'),
                            onChanged: (_) =>
                                requestId = SavingsApi.requestKey()),
                      ],
                      if (error != null)
                        Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(error!,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.error))),
                      const SizedBox(height: 20),
                      FilledButton(
                          onPressed: busy ? null : submit,
                          child: Text(busy
                              ? 'Menyimpan…'
                              : widget.allocation != null
                                  ? 'Pindahkan'
                                  : widget.reverse != null
                                      ? 'Catat koreksi'
                                      : widget.action == 'deposit'
                                          ? 'Setor'
                                          : widget.action == 'withdraw'
                                              ? 'Tarik'
                                              : 'Simpan target'))
                    ]))));
  }
}
