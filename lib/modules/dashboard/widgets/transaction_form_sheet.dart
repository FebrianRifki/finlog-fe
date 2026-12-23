import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/forms/form_error_state.dart';
import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/shared/widgets/app_text_field.dart';
import 'package:finlog_fe/shared/widgets/form_error_banner.dart';
import 'package:finlog_fe/shared/widgets/primary_button.dart';
import 'package:finlog_fe/shared/widgets/thousands_input_formatter.dart';

class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({
    super.key,
    this.initial,
    required this.month,
    required this.allocations,
    required this.onSubmit,
  });

  final TransactionModel? initial;
  final DateTime month;
  final List<BudgetAllocationModel> allocations;
  final Future<void> Function(CreateTransactionPayload payload) onSubmit;

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormErrorState _errors = FormErrorState();
  final RxBool _isSubmitting = false.obs;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  late final TextEditingController _dateController;
  late DateTime _date;
  TransactionType _type = TransactionType.expense;
  int _allocationId = 0;

  final _description = TextEditingController();
  final _items = <_ItemFields>[];
  String _manualAmount = '';

  bool get _itemized => _type == TransactionType.expense && _items.isNotEmpty;

  void _updateAmount() {
    _amountController.text = _itemized
        ? Formatters.amountInput(
            _items.fold<int>(0, (sum, row) => sum + row.item.subtotal))
        : _manualAmount;
    _errors.clearField('amount');
  }

  void _addItem() {
    if (_items.isEmpty) _manualAmount = _amountController.text;
    setState(() => _items.add(_ItemFields()));
    _updateAmount();
  }

  void _removeItem(_ItemFields row) {
    setState(() => _items.remove(row));
    row.dispose();
    _updateAmount();
  }

  String get _isoDate => Formatters.isoDate(_date);

  @override
  void initState() {
    super.initState();
    _date = Formatters.defaultTransactionDate(widget.month);
    final initial = widget.initial;
    if (initial != null) {
      _date = initial.date;
      _type = initial.type;
      _nameController.text = initial.name;
      _description.text = initial.description ?? '';
      _manualAmount = Formatters.amountInput(initial.amount);
      _amountController.text = _manualAmount;
      _items.addAll(initial.items.map((item) => _ItemFields(item)));
    }
    _dateController = TextEditingController(
      text: Formatters.shortDate(_date),
    );
  }

  @override
  void dispose() {
    _description.dispose();
    for (final row in _items) {
      row.dispose();
    }
    _nameController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _date = picked;
      _dateController.text = Formatters.shortDate(picked);
    });
    _errors.clearField('transaction_date');
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _errors.clear();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int? amount = Formatters.parseAmount(_amountController.text);
    if (amount == null) {
      _errors.setField('amount', 'Jumlah belum valid');
      return;
    }

    final CreateTransactionPayload payload = CreateTransactionPayload(
      description:
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      items: _itemized ? _items.map((row) => row.item).toList() : null,
      name: _nameController.text.trim(),
      type: _type,
      amount: amount,
      transactionDate: _isoDate,
      budgetAllocationId: _type == TransactionType.expense && _allocationId > 0
          ? _allocationId
          : null,
    );

    _isSubmitting.value = true;
    try {
      await widget.onSubmit(payload);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      _errors.apply(error);
      for (final entry in _errors.fields.entries) {
        if (entry.key == 'items' || entry.key.startsWith('items.')) {
          _errors.message.value = entry.value;
          break;
        }
      }
    } catch (_) {
      _errors.applyMessage('Transaksi gagal disimpan. Coba lagi.');
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.initial == null)
            _TypeChoice(
              type: _type,
              onChanged: (value) {
                setState(() {
                  if (_type != value && _items.isNotEmpty) {
                    if (!_itemized) _manualAmount = _amountController.text;
                    _type = value;
                    _updateAmount();
                  } else {
                    _type = value;
                  }
                  if (value == TransactionType.income) {
                    _allocationId = 0;
                  }
                });
                _errors.clearField('type');
              },
            ),
          Obx(() {
            final String? error = _errors['type'];
            if (error == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(
                error,
                style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
              ),
            );
          }),
          const SizedBox(height: 16),
          Obx(
            () => AppTextField(
              label: 'Nama transaksi',
              hint: _type == TransactionType.expense
                  ? 'Contoh: Belanja pasar'
                  : 'Contoh: Bonus proyek',
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              errorText: _errors['name'],
              validator: (value) =>
                  FormValidators.name(value, label: 'Nama transaksi'),
              onChanged: (_) => _errors.clearField('name'),
            ),
          ),
          const SizedBox(height: 14),
          Obx(
            () => AppTextField(
              label: 'Jumlah',
              hint: 'Contoh: 150.000',
              controller: _amountController,
              readOnly: _itemized,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: <TextInputFormatter>[
                ThousandsInputFormatter(),
              ],
              errorText: _errors['amount'],
              validator: (value) => FormValidators.amount(
                value,
                label: 'Jumlah',
              ),
              onChanged: (_) => _errors.clearField('amount'),
            ),
          ),
          const SizedBox(height: 14),
          if (widget.initial == null)
            Obx(
              () => AppTextField(
                label: 'Tanggal',
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                errorText: _errors['transaction_date'],
                suffixIcon: IconButton(
                  onPressed: _pickDate,
                  tooltip: 'Pilih tanggal',
                  icon: const Icon(Icons.calendar_today_outlined, size: 20),
                ),
                validator: (_) => FormValidators.date(_isoDate),
              ),
            ),
          if (widget.initial == null &&
              _type == TransactionType.expense) ...<Widget>[
            const SizedBox(height: 14),
            if (widget.allocations.isEmpty)
              Text(
                'Belum ada anggaran bulan ini. Transaksi tetap bisa dicatat '
                'tanpa pos.',
                style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              )
            else
              Obx(
                () => DropdownButtonFormField<int>(
                  initialValue: _allocationId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Pos pengeluaran (opsional)',
                    errorText: _errors['budget_allocation_id'],
                  ),
                  items: <DropdownMenuItem<int>>[
                    const DropdownMenuItem<int>(
                      value: 0,
                      child: Text('Tanpa pos'),
                    ),
                    ...widget.allocations.map(
                      (allocation) => DropdownMenuItem<int>(
                        value: allocation.id,
                        child: Text(
                          allocation.categoryName.isEmpty
                              ? allocation.itemName
                              : '${allocation.categoryName} · '
                                  '${allocation.itemName}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _allocationId = value ?? 0;
                    });
                    _errors.clearField('budget_allocation_id');
                  },
                ),
              ),
          ],
          const SizedBox(height: 14),
          Obx(() => AppTextField(
                label: 'Deskripsi (opsional)',
                controller: _description,
                maxLines: 2,
                errorText: _errors['description'],
                onChanged: (_) => _errors.clearField('description'),
                validator: (value) => FormValidators.maxLength(value,
                    max: 5000, label: 'Deskripsi'),
              )),
          if (_type == TransactionType.expense) ...[
            for (final row in _items)
              Column(key: ObjectKey(row), children: [
                const Divider(height: 28),
                AppTextField(
                  label: 'Nama barang',
                  controller: row.name,
                  validator: (value) =>
                      FormValidators.name(value, label: 'Nama barang'),
                  suffixIcon: IconButton(
                    tooltip: 'Hapus rincian',
                    icon: const Icon(Icons.close),
                    onPressed: () => _removeItem(row),
                  ),
                ),
                const SizedBox(height: 12),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                      child: AppTextField(
                    label: 'Qty',
                    controller: row.quantity,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (_) =>
                        row.item.quantity < 1 || row.item.quantity > 4294967295
                            ? 'Qty tidak valid'
                            : null,
                    onChanged: (_) => _updateAmount(),
                  )),
                  const SizedBox(width: 10),
                  Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: 'Harga satuan',
                        controller: row.price,
                        prefixText: 'Rp ',
                        keyboardType: TextInputType.number,
                        inputFormatters: [ThousandsInputFormatter()],
                        validator: (value) =>
                            FormValidators.amount(value, label: 'Harga'),
                        onChanged: (_) => _updateAmount(),
                      )),
                ]),
                Align(
                    alignment: Alignment.centerRight,
                    child: ListenableBuilder(
                      listenable: Listenable.merge([row.quantity, row.price]),
                      builder: (_, __) => Text(
                          'Subtotal ${Formatters.currency(row.item.subtotal)}'),
                    )),
              ]),
            TextButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Tambah rincian (opsional)')),
            if (_itemized)
              ValueListenableBuilder(
                valueListenable: _amountController,
                builder: (_, value, __) => Text('Total Rp ${value.text}',
                    textAlign: TextAlign.end, style: textTheme.titleMedium),
              ),
          ],
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FormErrorBanner(message: _errors.message.value),
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => PrimaryButton(
              label: 'Simpan transaksi',
              loadingLabel: 'Menyimpan',
              isLoading: _isSubmitting.value,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice({required this.type, required this.onChanged});

  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Jenis transaksi',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: _TypeButton(
                label: 'Pengeluaran',
                selected: type == TransactionType.expense,
                onPressed: () => onChanged(TransactionType.expense),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TypeButton(
                label: 'Pemasukan',
                selected: type == TransactionType.income,
                onPressed: () => onChanged(TransactionType.income),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return FilledButton(
        onPressed: onPressed,
        child: Text(label),
      );
    }

    return OutlinedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _ItemFields {
  _ItemFields([TransactionItem? item])
      : name = TextEditingController(text: item?.name),
        quantity =
            TextEditingController(text: (item?.quantity ?? 1).toString()),
        price = TextEditingController(
            text: Formatters.amountInput(item?.unitPrice));

  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController price;

  TransactionItem get item => TransactionItem(
        name: name.text.trim(),
        quantity: int.tryParse(quantity.text) ?? 0,
        unitPrice: Formatters.parseAmount(price.text) ?? 0,
      );

  void dispose() {
    name.dispose();
    quantity.dispose();
    price.dispose();
  }
}
