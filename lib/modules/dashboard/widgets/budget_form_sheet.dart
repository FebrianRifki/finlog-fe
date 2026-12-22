import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/forms/form_error_state.dart';
import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/shared/widgets/app_text_field.dart';
import 'package:finlog_fe/shared/widgets/form_error_banner.dart';
import 'package:finlog_fe/shared/widgets/primary_button.dart';
import 'package:finlog_fe/shared/widgets/thousands_input_formatter.dart';

class BudgetFormSheet extends StatefulWidget {
  const BudgetFormSheet({
    super.key,
    required this.monthLabel,
    required this.onSubmit,
    this.initialIncome,
  });

  final String monthLabel;
  final int? initialIncome;
  final Future<void> Function(int incomeAmount) onSubmit;

  @override
  State<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends State<BudgetFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormErrorState _errors = FormErrorState();
  final RxBool _isSubmitting = false.obs;
  late final TextEditingController _incomeController;

  @override
  void initState() {
    super.initState();
    final int? initial = widget.initialIncome;
    _incomeController = TextEditingController(
      text: initial == null ? '' : Formatters.decimal(initial),
    );
  }

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _errors.clear();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int? amount = Formatters.parseAmount(_incomeController.text);
    if (amount == null) {
      _errors.setField('income_amount', 'Pemasukan belum valid');
      return;
    }

    _isSubmitting.value = true;
    try {
      await widget.onSubmit(amount);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      _errors.apply(error);
      if (_errors['income_amount'] == null && _errors['period'] != null) {
        _errors.message.value = _errors['period']!;
      }
    } catch (_) {
      _errors.applyMessage('Pemasukan gagal disimpan. Coba lagi.');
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
          Text(
            'Isi pemasukan awal saja. Dashboard otomatis menambahkan '
            'pemasukan yang kamu catat sebagai transaksi.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 18),
          Obx(
            () => AppTextField(
              label: 'Pemasukan ${widget.monthLabel}',
              hint: 'Contoh: 8.500.000',
              controller: _incomeController,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                ThousandsInputFormatter(),
              ],
              errorText: _errors['income_amount'],
              validator: (value) => FormValidators.amount(
                value,
                label: 'Pemasukan',
              ),
              onChanged: (_) => _errors.clearField('income_amount'),
            ),
          ),
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FormErrorBanner(message: _errors.message.value),
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => PrimaryButton(
              label: 'Simpan pemasukan',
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
