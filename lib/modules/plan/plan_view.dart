import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/core/utils/formatters.dart';
import 'package:finlog_fe/data/models/allocation_item_model.dart';
import 'package:finlog_fe/data/models/budget_allocation_model.dart';
import 'package:finlog_fe/data/models/category_model.dart';
import 'package:finlog_fe/modules/dashboard/widgets/budget_form_sheet.dart';
import 'package:finlog_fe/modules/plan/plan_controller.dart';
import 'package:finlog_fe/modules/plan/widgets/plan_forms.dart';
import 'package:finlog_fe/shared/layout/responsive.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/app_form_sheet.dart';
import 'package:finlog_fe/shared/widgets/confirm_dialog.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';
import 'package:finlog_fe/shared/widgets/ledger_progress.dart';
import 'package:finlog_fe/shared/widgets/month_selector.dart';
import 'package:finlog_fe/shared/widgets/section_header.dart';

class PlanView extends GetView<PlanController> {
  const PlanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Rencana'),
            Obx(
              () => Text(
                controller.monthLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.inkMuted,
                    ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Obx(
            () => IconButton(
              tooltip: 'Muat ulang rencana',
              onPressed: controller.isLoading.value
                  ? null
                  : () => controller.load(showSpinner: false),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.budget.value == null &&
            controller.categories.isEmpty &&
            controller.errorMessage.value.isEmpty) {
          return _PlanLoading(monthLabel: controller.monthLabel);
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.budget.value == null &&
            controller.categories.isEmpty) {
          return _PlanError(
            message: controller.errorMessage.value,
            onRetry: controller.load,
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.load(showSpinner: false),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: Responsive.pagePadding(constraints.maxWidth),
                ),
                children: <Widget>[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              MonthSelector(
                                month: controller.month,
                                onPrevious: controller.isLoading.value
                                    ? () {}
                                    : () => controller.previousMonth(),
                                onNext: controller.isLoading.value
                                    ? () {}
                                    : () => controller.nextMonth(),
                              ),
                            ],
                          ),
                          if (controller
                              .errorMessage.value.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 14),
                            _PlanErrorBanner(
                              message: controller.errorMessage.value,
                            ),
                          ],
                          const SizedBox(height: 24),
                          _BudgetSection(
                            controller: controller,
                            onEdit: () => _openBudgetForm(context),
                          ),
                          const SizedBox(height: 32),
                          _AllocationsSection(
                            controller: controller,
                            onAdd: () => _openCreateAllocation(context),
                            onSetupBudget: () => _openBudgetForm(context),
                            onEdit: (allocation) =>
                                _openEditAllocation(context, allocation),
                            onDelete: (allocation) =>
                                _confirmDeleteAllocation(context, allocation),
                          ),
                          const SizedBox(height: 32),
                          _CategoriesSection(
                            controller: controller,
                            onAddCategory: () => _openCategoryForm(context),
                            onEditCategory: (category) =>
                                _openCategoryForm(context, category: category),
                            onDeleteCategory: (category) =>
                                _confirmDeleteCategory(context, category),
                            onAddItem: (category) =>
                                _openItemForm(context, category: category),
                            onEditItem: (item) =>
                                _openItemForm(context, item: item),
                            onDeleteItem: (item) =>
                                _confirmDeleteItem(context, item),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }

  Future<void> _openBudgetForm(BuildContext context) async {
    final bool? saved = await showAppForm<bool>(
      context: context,
      title: controller.hasBudget
          ? 'Ubah pemasukan ${controller.monthLabel}'
          : 'Buat pemasukan ${controller.monthLabel}',
      description: controller.hasBudget
          ? 'Perubahan pemasukan langsung memengaruhi sisa alokasi.'
          : 'Pemasukan menjadi batas seluruh target pos bulan ini.',
      builder: (_) => BudgetFormSheet(
        monthLabel: controller.monthLabel,
        initialIncome: controller.hasBudget ? controller.income : null,
        onSubmit: controller.saveBudget,
      ),
    );

    if (saved == true && context.mounted) {
      _notify(context, 'Pemasukan ${controller.monthLabel} tersimpan.');
    }
  }

  Future<void> _openCategoryForm(
    BuildContext context, {
    CategoryModel? category,
  }) async {
    final bool? saved = await showAppForm<bool>(
      context: context,
      title: category == null ? 'Tambah kategori' : 'Ubah kategori',
      description:
          'Kategori mengelompokkan beberapa pos pengeluaran yang sejenis.',
      builder: (_) => CategoryFormSheet(
        initialName: category?.name,
        onSubmit: (name) => category == null
            ? controller.createCategory(name)
            : controller.updateCategory(category.id, name),
      ),
    );

    if (saved == true && context.mounted) {
      _notify(context,
          category == null ? 'Kategori dibuat.' : 'Kategori disimpan.');
    }
  }

  Future<void> _openItemForm(
    BuildContext context, {
    CategoryModel? category,
    AllocationItemModel? item,
  }) async {
    if (controller.categories.isEmpty) {
      _notify(context, 'Buat kategori lebih dulu sebelum menambah pos.');
      return;
    }

    final bool? saved = await showAppForm<bool>(
      context: context,
      title: item == null ? 'Tambah pos' : 'Ubah pos',
      description:
          'Pos adalah baris pengeluaran yang nanti diberi target bulanan.',
      builder: (_) => AllocationItemFormSheet(
        categories: controller.categories,
        initialCategoryId: item?.categoryId ?? category?.id,
        initialName: item?.name,
        onSubmit: (categoryId, name) => item == null
            ? controller.createItem(categoryId, name)
            : controller.updateItem(item.id, categoryId, name),
      ),
    );

    if (saved == true && context.mounted) {
      _notify(context, item == null ? 'Pos dibuat.' : 'Pos disimpan.');
    }
  }

  Future<void> _openCreateAllocation(BuildContext context) async {
    if (!controller.hasBudget) {
      _notify(context, 'Atur pemasukan bulan ini sebelum menambah alokasi.');
      return;
    }

    final List<AllocationItemModel> available =
        controller.availableItemsForAllocation;
    if (available.isEmpty) {
      _notify(context, 'Semua pos sudah punya alokasi bulan ini.');
      return;
    }

    final bool? saved = await showAppForm<bool>(
      context: context,
      title: 'Tambah alokasi',
      description:
          'Tentukan target pengeluaran untuk satu pos di ${controller.monthLabel}.',
      builder: (_) => AllocationFormSheet(
        items: available,
        onSubmit: controller.createAllocation,
      ),
    );

    if (saved == true && context.mounted) {
      _notify(context, 'Alokasi ditambahkan.');
    }
  }

  Future<void> _openEditAllocation(
    BuildContext context,
    BudgetAllocationModel allocation,
  ) async {
    final AllocationItemModel? item = allocation.allocationItem;
    if (item == null) {
      _notify(context, 'Data pos untuk alokasi ini tidak tersedia.');
      return;
    }

    final bool? saved = await showAppForm<bool>(
      context: context,
      title: 'Ubah target alokasi',
      description: 'Pos: ${allocation.itemName}.',
      builder: (_) => AllocationFormSheet(
        items: <AllocationItemModel>[item],
        initialItemId: item.id,
        initialTarget: allocation.targetAmount,
        isEditing: true,
        onSubmit: (_, target) =>
            controller.updateAllocation(allocation.id, target),
      ),
    );

    if (saved == true && context.mounted) {
      _notify(context, 'Target alokasi disimpan.');
    }
  }

  Future<void> _confirmDeleteAllocation(
    BuildContext context,
    BudgetAllocationModel allocation,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus alokasi?',
      message:
          '"${allocation.itemName}" akan dihapus dari rencana ${controller.monthLabel}.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed) return;

    try {
      await controller.deleteAllocation(allocation.id);
      if (context.mounted) _notify(context, 'Alokasi dihapus.');
    } on ApiException catch (error) {
      if (context.mounted) _notify(context, error.displayMessage);
    } catch (_) {
      if (context.mounted) {
        _notify(context, 'Alokasi gagal dihapus. Coba lagi.');
      }
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    CategoryModel category,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus kategori?',
      message: '"${category.name}" akan dihapus dari daftar. Pastikan pos di '
          'dalamnya sudah tidak dipakai.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed) return;

    try {
      await controller.deleteCategory(category.id);
      if (context.mounted) _notify(context, 'Kategori dihapus.');
    } on ApiException catch (error) {
      if (context.mounted) _notify(context, error.displayMessage);
    } catch (_) {
      if (context.mounted) {
        _notify(context, 'Kategori gagal dihapus. Coba lagi.');
      }
    }
  }

  Future<void> _confirmDeleteItem(
    BuildContext context,
    AllocationItemModel item,
  ) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Hapus pos?',
      message: '"${item.name}" akan dihapus dari daftar pos. Alokasi bulan ini '
          'untuk pos tersebut juga tidak akan tampil.',
      confirmLabel: 'Hapus',
      destructive: true,
    );

    if (!confirmed) return;

    try {
      await controller.deleteItem(item.id);
      if (context.mounted) _notify(context, 'Pos dihapus.');
    } on ApiException catch (error) {
      if (context.mounted) _notify(context, error.displayMessage);
    } catch (_) {
      if (context.mounted) _notify(context, 'Pos gagal dihapus. Coba lagi.');
    }
  }

  void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection({required this.controller, required this.onEdit});

  final PlanController controller;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Pemasukan ${controller.monthLabel}',
          subtitle: 'Batas seluruh target pos pada bulan ini.',
          trailing: TextButton(
            onPressed: onEdit,
            child: Text(controller.hasBudget ? 'Ubah' : 'Atur'),
          ),
        ),
        const SizedBox(height: 14),
        if (!controller.hasBudget)
          EmptyState(
            icon: Icons.edit_calendar_outlined,
            title: 'Belum ada pemasukan',
            message:
                'Isi pemasukan bulan ini supaya target pos dan sisa uang bisa '
                'dihitung.',
            actionLabel: 'Atur pemasukan',
            onAction: onEdit,
          )
        else
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.paperRaised,
              border: Border.all(color: AppColors.rule),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Pemasukan',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ),
                    AmountText(
                      controller.income,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                _AmountRow(
                  label: 'Dialokasikan',
                  value: controller.totalAllocated,
                ),
                const SizedBox(height: 8),
                _AmountRow(
                  label: 'Belum dialokasikan',
                  value: controller.unallocated,
                  color: controller.unallocated < 0 ? AppColors.danger : null,
                  emphasize: true,
                ),
                const SizedBox(height: 8),
                _AmountRow(
                  label: 'Pengeluaran tercatat',
                  value: controller.totalExpense,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AllocationsSection extends StatelessWidget {
  const _AllocationsSection({
    required this.controller,
    required this.onAdd,
    required this.onSetupBudget,
    required this.onEdit,
    required this.onDelete,
  });

  final PlanController controller;
  final VoidCallback onAdd;
  final VoidCallback onSetupBudget;
  final ValueChanged<BudgetAllocationModel> onEdit;
  final ValueChanged<BudgetAllocationModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final bool canAdd = controller.hasBudget &&
        controller.availableItemsForAllocation.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Alokasi bulan ini',
          subtitle: 'Target pengeluaran tiap pos, bukan realisasi.',
          trailing: TextButton(
            onPressed: canAdd ? onAdd : null,
            child: const Text('Tambah'),
          ),
        ),
        const SizedBox(height: 14),
        if (!controller.hasBudget)
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Alokasi menunggu pemasukan',
            message:
                'Atur pemasukan bulan ini dulu, lalu bagi ke pos pengeluaran.',
            actionLabel: 'Atur pemasukan',
            onAction: onSetupBudget,
          )
        else if (controller.items.isEmpty)
          const EmptyState(
            icon: Icons.list_alt_outlined,
            title: 'Belum ada pos',
            message:
                'Buat kategori dan pos lebih dulu. Setelah itu pos bisa diberi '
                'target bulanan.',
          )
        else if (controller.allocations.isEmpty)
          EmptyState(
            icon: Icons.pie_chart_outline,
            title: 'Belum ada alokasi',
            message: 'Pilih pos yang ingin diberi target, lalu isi nominalnya.',
            actionLabel: canAdd ? 'Tambah alokasi' : null,
            onAction: canAdd ? onAdd : null,
          )
        else
          Column(
            children: <Widget>[
              for (int index = 0;
                  index < controller.allocations.length;
                  index++) ...<Widget>[
                _AllocationRow(
                  controller: controller,
                  allocation: controller.allocations[index],
                  onEdit: () => onEdit(controller.allocations[index]),
                  onDelete: () => onDelete(controller.allocations[index]),
                ),
                if (index != controller.allocations.length - 1)
                  const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({
    required this.controller,
    required this.allocation,
    required this.onEdit,
    required this.onDelete,
  });

  final PlanController controller;
  final BudgetAllocationModel allocation;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int spent = controller.spentForAllocation(allocation);
    final int remaining = allocation.targetAmount - spent;
    final double ratio = controller.ratioForAllocation(allocation);
    final LedgerStatus status = ledgerStatusFor(ratio);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      decoration: BoxDecoration(
        color: AppColors.paperRaised,
        border: Border.all(color: AppColors.rule),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(allocation.itemName, style: textTheme.titleSmall),
                    if (allocation.categoryName.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        allocation.categoryName,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AmountText(
                allocation.targetAmount,
                style: textTheme.titleSmall,
              ),
              PopupMenuButton<String>(
                tooltip: 'Aksi alokasi',
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Ubah target'),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Hapus alokasi'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          LedgerProgress(
            ratio: ratio,
            semanticLabel: 'Terpakai ${Formatters.currency(spent)} dari target '
                '${Formatters.currency(allocation.targetAmount)}',
          ),
          const SizedBox(height: 6),
          Text(
            '${ledgerStatusLabel(status)}. Terpakai '
            '${Formatters.currency(spent)}, sisa '
            '${Formatters.currency(remaining < 0 ? 0 : remaining)}.',
            style: textTheme.bodySmall?.copyWith(
              color: ledgerStatusTextColor(status),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({
    required this.controller,
    required this.onAddCategory,
    required this.onEditCategory,
    required this.onDeleteCategory,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  final PlanController controller;
  final VoidCallback onAddCategory;
  final ValueChanged<CategoryModel> onEditCategory;
  final ValueChanged<CategoryModel> onDeleteCategory;
  final ValueChanged<CategoryModel> onAddItem;
  final ValueChanged<AllocationItemModel> onEditItem;
  final ValueChanged<AllocationItemModel> onDeleteItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Kategori dan pos',
          subtitle:
              'Kategori mengelompokkan pos. Hapus hanya data yang tidak dipakai.',
          trailing: TextButton.icon(
            onPressed: onAddCategory,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Kategori'),
          ),
        ),
        const SizedBox(height: 14),
        if (controller.categories.isEmpty)
          EmptyState(
            icon: Icons.category_outlined,
            title: 'Belum ada kategori',
            message: 'Mulai dari satu kategori, misalnya Kebutuhan rumah, lalu '
                'tambahkan pos di dalamnya.',
            actionLabel: 'Tambah kategori',
            onAction: onAddCategory,
          )
        else
          Column(
            children: <Widget>[
              for (int index = 0;
                  index < controller.categories.length;
                  index++) ...<Widget>[
                _CategoryCard(
                  controller: controller,
                  category: controller.categories[index],
                  onEditCategory: () =>
                      onEditCategory(controller.categories[index]),
                  onDeleteCategory: () =>
                      onDeleteCategory(controller.categories[index]),
                  onAddItem: () => onAddItem(controller.categories[index]),
                  onEditItem: onEditItem,
                  onDeleteItem: onDeleteItem,
                ),
                if (index != controller.categories.length - 1)
                  const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.controller,
    required this.category,
    required this.onEditCategory,
    required this.onDeleteCategory,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
  });

  final PlanController controller;
  final CategoryModel category;
  final VoidCallback onEditCategory;
  final VoidCallback onDeleteCategory;
  final VoidCallback onAddItem;
  final ValueChanged<AllocationItemModel> onEditItem;
  final ValueChanged<AllocationItemModel> onDeleteItem;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<AllocationItemModel> categoryItems =
        controller.itemsForCategory(category.id);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.paperRaised,
        border: Border.all(color: AppColors.rule),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(category.name, style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        '${categoryItems.length} pos',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Aksi kategori',
                  onSelected: (value) {
                    if (value == 'edit') onEditCategory();
                    if (value == 'delete') onDeleteCategory();
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('Ubah kategori'),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Hapus kategori'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (categoryItems.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Text(
                'Belum ada pos di kategori ini.',
                style: textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
            )
          else
            for (int index = 0;
                index < categoryItems.length;
                index++) ...<Widget>[
              _ItemRow(
                item: categoryItems[index],
                allocation:
                    controller.allocationForItem(categoryItems[index].id),
                onEdit: () => onEditItem(categoryItems[index]),
                onDelete: () => onDeleteItem(categoryItems[index]),
              ),
              if (index != categoryItems.length - 1)
                const Divider(height: 1, indent: 16, endIndent: 16),
            ],
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
            child: TextButton.icon(
              onPressed: onAddItem,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah pos'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.allocation,
    required this.onEdit,
    required this.onDelete,
  });

  final AllocationItemModel item;
  final BudgetAllocationModel? allocation;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(item.name, style: textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  allocation == null
                      ? 'Belum dialokasikan bulan ini'
                      : 'Target ${Formatters.currency(allocation!.targetAmount)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: allocation == null
                        ? AppColors.inkMuted
                        : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi pos',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'edit',
                child: Text('Ubah pos'),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text('Hapus pos'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.color,
    this.emphasize = false,
  });

  final String label;
  final int value;
  final Color? color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ),
        const SizedBox(width: 12),
        AmountText(
          value,
          style: (emphasize ? textTheme.titleMedium : textTheme.bodyMedium)
              ?.copyWith(
            color: color,
            fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PlanLoading extends StatelessWidget {
  const _PlanLoading({required this.monthLabel});

  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Memuat rencana $monthLabel',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
          ),
        ],
      ),
    );
  }
}

class _PlanError extends StatelessWidget {
  const _PlanError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function({bool showSpinner}) onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            Text(
              'Rencana gagal dimuat',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
                  ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => onRetry(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanErrorBanner extends StatelessWidget {
  const _PlanErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerWash,
        border: Border.all(color: AppColors.danger.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.error_outline,
            size: 20,
            color: AppColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
