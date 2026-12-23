import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/forms/form_error_state.dart';
import 'package:finlog_fe/core/forms/form_validators.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/allocation_item_model.dart';
import 'package:finlog_fe/data/models/category_model.dart';
import 'package:finlog_fe/shared/widgets/app_text_field.dart';
import 'package:finlog_fe/shared/widgets/form_error_banner.dart';
import 'package:finlog_fe/shared/widgets/primary_button.dart';
import 'package:finlog_fe/shared/widgets/thousands_input_formatter.dart';

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({
    super.key,
    required this.onSubmit,
    this.initialName,
  });

  final String? initialName;
  final Future<void> Function(String name) onSubmit;

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormErrorState _errors = FormErrorState();
  final RxBool _isSubmitting = false.obs;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _errors.clear();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _isSubmitting.value = true;
    try {
      await widget.onSubmit(_nameController.text.trim());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      _errors.apply(error);
    } catch (_) {
      _errors.applyMessage('Kategori gagal disimpan. Coba lagi.');
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Obx(
            () => AppTextField(
              label: 'Nama kategori',
              hint: 'Contoh: Kebutuhan rumah',
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              errorText: _errors['name'],
              validator: (value) =>
                  FormValidators.name(value, label: 'Nama kategori'),
              onChanged: (_) => _errors.clearField('name'),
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
              label: 'Simpan kategori',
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

class AllocationItemFormSheet extends StatefulWidget {
  const AllocationItemFormSheet({
    super.key,
    required this.categories,
    required this.onSubmit,
    this.initialCategoryId,
    this.initialName,
  });

  final List<CategoryModel> categories;
  final int? initialCategoryId;
  final String? initialName;
  final Future<void> Function(int categoryId, String name) onSubmit;

  @override
  State<AllocationItemFormSheet> createState() =>
      _AllocationItemFormSheetState();
}

class _AllocationItemFormSheetState extends State<AllocationItemFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormErrorState _errors = FormErrorState();
  final RxBool _isSubmitting = false.obs;
  late final TextEditingController _nameController;
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _categoryId = widget.initialCategoryId ??
        (widget.categories.isEmpty ? null : widget.categories.first.id);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _errors.clear();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int? categoryId = _categoryId;
    if (categoryId == null) {
      _errors.setField('category_id', 'Kategori wajib dipilih');
      return;
    }

    _isSubmitting.value = true;
    try {
      await widget.onSubmit(categoryId, _nameController.text.trim());
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      _errors.apply(error);
    } catch (_) {
      _errors.applyMessage('Pos gagal disimpan. Coba lagi.');
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Obx(
            () => DropdownButtonFormField<int>(
              initialValue: _categoryId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Kategori',
                errorText: _errors['category_id'],
              ),
              items: widget.categories
                  .map(
                    (category) => DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  )
                  .toList(),
              validator: (value) =>
                  value == null ? 'Kategori wajib dipilih' : null,
              onChanged: (value) {
                setState(() {
                  _categoryId = value;
                });
                _errors.clearField('category_id');
              },
            ),
          ),
          const SizedBox(height: 14),
          Obx(
            () => AppTextField(
              label: 'Nama pos',
              hint: 'Contoh: Belanja bulanan',
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              errorText: _errors['name'],
              validator: (value) =>
                  FormValidators.name(value, label: 'Nama pos'),
              onChanged: (_) => _errors.clearField('name'),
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
              label: 'Simpan pos',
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

class AllocationFormSheet extends StatefulWidget {
  const AllocationFormSheet({
    super.key,
    required this.items,
    required this.onSubmit,
    this.initialItemId,
    this.initialTarget,
    this.isEditing = false,
  });

  final List<AllocationItemModel> items;
  final int? initialItemId;
  final int? initialTarget;
  final bool isEditing;
  final Future<void> Function(int itemId, int targetAmount) onSubmit;

  @override
  State<AllocationFormSheet> createState() => _AllocationFormSheetState();
}

class _AllocationFormSheetState extends State<AllocationFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FormErrorState _errors = FormErrorState();
  final RxBool _isSubmitting = false.obs;
  late final TextEditingController _targetController;
  int? _itemId;

  @override
  void initState() {
    super.initState();
    final int? initialTarget = widget.initialTarget;
    _targetController = TextEditingController(
      text: initialTarget == null ? '' : Formatters.decimal(initialTarget),
    );
    _itemId = widget.initialItemId ??
        (widget.items.isEmpty ? null : widget.items.first.id);
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _errors.clear();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final int? itemId = _itemId;
    if (itemId == null) {
      _errors.setField('allocation_item_id', 'Pos wajib dipilih');
      return;
    }

    final int? target = Formatters.parseAmount(_targetController.text);
    if (target == null) {
      _errors.setField('target_amount', 'Target belum valid');
      return;
    }

    _isSubmitting.value = true;
    try {
      await widget.onSubmit(itemId, target);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      _errors.apply(error);
      if (_errors['allocation_item_id'] == null &&
          _errors['monthly_budget_id'] != null) {
        _errors.message.value = _errors['monthly_budget_id']!;
      }
    } catch (_) {
      _errors.applyMessage('Alokasi gagal disimpan. Coba lagi.');
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.items.isEmpty)
            Text(
              'Belum ada pos yang bisa dialokasikan. Buat kategori dan pos '
              'lebih dulu.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
            )
          else
            Obx(
              () => DropdownButtonFormField<int>(
                initialValue: _itemId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Pos anggaran',
                  errorText: _errors['allocation_item_id'],
                ),
                items: widget.items
                    .map(
                      (item) => DropdownMenuItem<int>(
                        value: item.id,
                        child: Text(
                          item.category == null
                              ? item.name
                              : '${item.category!.name} · ${item.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? 'Pos wajib dipilih' : null,
                onChanged: widget.isEditing
                    ? null
                    : (value) {
                        setState(() {
                          _itemId = value;
                        });
                        _errors.clearField('allocation_item_id');
                      },
              ),
            ),
          const SizedBox(height: 14),
          Obx(
            () => AppTextField(
              label: 'Target pengeluaran',
              hint: 'Contoh: 2.000.000',
              controller: _targetController,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                ThousandsInputFormatter(),
              ],
              errorText: _errors['target_amount'],
              validator: (value) => FormValidators.amount(
                value,
                label: 'Target',
              ),
              onChanged: (_) => _errors.clearField('target_amount'),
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
              label: widget.isEditing ? 'Simpan target' : 'Tambah anggaran',
              loadingLabel: 'Menyimpan',
              isLoading: _isSubmitting.value,
              onPressed: widget.items.isEmpty ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
