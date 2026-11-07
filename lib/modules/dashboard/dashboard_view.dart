import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:finlog_fe/core/auth/auth_store.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/modules/dashboard/dashboard_controller.dart';
import 'package:finlog_fe/modules/dashboard/widgets/allocations_section.dart';
import 'package:finlog_fe/modules/dashboard/widgets/balance_section.dart';
import 'package:finlog_fe/modules/dashboard/widgets/budget_form_sheet.dart';
import 'package:finlog_fe/modules/dashboard/widgets/ledger_summary.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transaction_form_sheet.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transactions_section.dart';
import 'package:finlog_fe/routes/app_routes.dart';
import 'package:finlog_fe/shared/layout/responsive.dart';
import 'package:finlog_fe/shared/widgets/app_form_sheet.dart';
import 'package:finlog_fe/shared/widgets/confirm_dialog.dart';
import 'package:finlog_fe/shared/widgets/empty_state.dart';
import 'package:finlog_fe/shared/widgets/month_selector.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthStore auth = Get.find<AuthStore>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('FinLog'),
            Obx(
              () => Text(
                auth.user.value == null
                    ? 'Buku kas bulanan'
                    : 'Halo, ${auth.user.value!.name}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.inkMuted,
                    ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Buka rencana',
            onPressed: () => Get.toNamed(AppRoutes.plan),
            icon: const Icon(Icons.tune_rounded),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Muat ulang catatan',
              onPressed: controller.isLoading.value
                  ? null
                  : () => controller.load(showSpinner: false),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Keluar dari akun',
            onPressed: () => _confirmLogout(context, auth),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.budget.value == null &&
            controller.errorMessage.value.isEmpty) {
          return _LoadingState(monthLabel: controller.monthLabel);
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.budget.value == null) {
          return _ErrorState(
            monthLabel: controller.monthLabel,
            message: controller.errorMessage.value,
            onRetry: controller.load,
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.load(showSpinner: false),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final bool wide = Responsive.isWide(width);

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: Responsive.pagePadding(width),
                ),
                children: <Widget>[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: Responsive.contentMaxWidth,
                      ),
                      child: _DashboardContent(
                        controller: controller,
                        wide: wide,
                        onAddTransaction: () => _openTransactionForm(context),
                        onEditBudget: () => _openBudgetForm(context),
                        onOpenPlan: () => Get.toNamed(AppRoutes.plan),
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

  Future<void> _confirmLogout(BuildContext context, AuthStore auth) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Keluar dari FinLog?',
      message: 'Anda perlu masuk kembali untuk membuka catatan ini.',
      confirmLabel: 'Keluar',
      destructive: true,
    );

    if (!confirmed) return;

    await auth.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> _openBudgetForm(BuildContext context) async {
    final bool? saved = await showAppForm<bool>(
      context: context,
      title: controller.hasBudget
          ? 'Ubah pemasukan ${controller.monthLabel}'
          : 'Buat rencana ${controller.monthLabel}',
      description: controller.hasBudget
          ? 'Perubahan pemasukan langsung memengaruhi sisa dan alokasi.'
          : 'Mulai dari pemasukan bulan ini, lalu bagi ke pos.',
      builder: (_) => BudgetFormSheet(
        monthLabel: controller.monthLabel,
        initialIncome: controller.hasBudget ? controller.income : null,
        onSubmit: controller.saveBudget,
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Pemasukan ${controller.monthLabel} tersimpan.')),
      );
    }
  }

  Future<void> _openTransactionForm(BuildContext context) async {
    final bool? saved = await showAppForm<bool>(
      context: context,
      title: 'Catat transaksi',
      description:
          'Transaksi masuk ke periode ${controller.monthLabel}. Pos alokasi '
          'boleh dikosongkan.',
      builder: (_) => TransactionFormSheet(
        month: controller.month,
        allocations: controller.allocations,
        onSubmit: controller.addTransaction,
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi tersimpan.')),
      );
    }
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.controller,
    required this.wide,
    required this.onAddTransaction,
    required this.onEditBudget,
    required this.onOpenPlan,
  });

  final DashboardController controller;
  final bool wide;
  final VoidCallback onAddTransaction;
  final VoidCallback onEditBudget;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final Widget mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (!controller.hasBudget) ...<Widget>[
          EmptyState(
            icon: Icons.edit_calendar_outlined,
            title: 'Belum ada rencana ${controller.monthLabel}',
            message:
                'Tentukan pemasukan bulan ini supaya sisa uang dan batas tiap '
                'pos bisa dihitung.',
            actionLabel: 'Buat rencana',
            onAction: onEditBudget,
          ),
          const SizedBox(height: 26),
        ],
        BalanceSection(
          controller: controller,
          onAddTransaction: onAddTransaction,
          onEditBudget: onEditBudget,
          onOpenPlan: onOpenPlan,
        ),
        const SizedBox(height: 30),
        AllocationsSection(controller: controller, onOpenPlan: onOpenPlan),
        const SizedBox(height: 30),
        TransactionsSection(
          controller: controller,
          onAdd: onAddTransaction,
        ),
      ],
    );

    return Column(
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
            const Spacer(),
            if (wide)
              TextButton.icon(
                onPressed: onOpenPlan,
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Kelola rencana'),
              ),
          ],
        ),
        if (controller.errorMessage.value.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          _ErrorBanner(message: controller.errorMessage.value),
        ],
        const SizedBox(height: 22),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 3, child: mainColumn),
              const SizedBox(width: 28),
              SizedBox(
                width: 320,
                child: LedgerSummary(controller: controller),
              ),
            ],
          )
        else ...<Widget>[
          mainColumn,
          const SizedBox(height: 26),
          LedgerSummary(controller: controller),
        ],
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.monthLabel});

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
            'Memuat catatan $monthLabel',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.monthLabel,
    required this.message,
    required this.onRetry,
  });

  final String monthLabel;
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
              'Catatan $monthLabel gagal dimuat',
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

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
