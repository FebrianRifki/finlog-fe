import 'package:finlog_fe/core/utils/formatters.dart';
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
import 'package:finlog_fe/shared/widgets/month_selector.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key, this.openPlan, this.openSavings});
  final VoidCallback? openPlan, openSavings;

  @override
  Widget build(BuildContext context) {
    final AuthStore auth = Get.find<AuthStore>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        toolbarHeight: 68,
        title: Obx(() {
          final name = auth.user.value?.name.trim() ?? '';
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FinLog',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Newsreader',
                        color: AppColors.primaryStrong,
                        letterSpacing: -.8)),
                Text(name.isEmpty ? 'Buku kas bulanan' : 'Halo, $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall),
              ]);
        }),
        actions: [
          if (openPlan == null)
            TextButton.icon(
                onPressed: _openPlan,
                icon: const Icon(Icons.pie_chart_outline_rounded, size: 18),
                label: const Text('Rencana')),
          PopupMenuButton<String>(
            tooltip: 'Menu akun',
            onSelected: (action) {
              if (action == 'refresh') controller.load(showSpinner: false);
              if (action == 'logout') _confirmLogout(context, auth);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: 'refresh', child: Text('Muat ulang catatan')),
              PopupMenuItem(value: 'logout', child: Text('Keluar dari akun')),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: GetBuilder<DashboardController>(builder: (controller) {
        if (controller.isLoading.value) {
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
                  vertical: 8,
                  horizontal: Responsive.pagePadding(width),
                ),
                children: <Widget>[
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: controller.hasBudget && wide
                            ? Responsive.contentMaxWidth
                            : 680,
                      ),
                      child: _DashboardContent(
                        controller: controller,
                        wide: wide,
                        onAddTransaction: () => _openTransactionForm(context),
                        onEditBudget: () => _openBudgetForm(context),
                        onOpenPlan: _openPlan,
                        openSavings: openSavings,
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

  Future<void> _openPlan() async {
    if (openPlan != null) {
      openPlan!();
      return;
    }
    final dashboard = controller;
    final month = dashboard.month;
    await Get.toNamed(AppRoutes.plan);
    if (!dashboard.isClosed) {
      await dashboard.refreshAfterPlan(month);
    }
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
          : 'Buat anggaran ${controller.monthLabel}',
      description: controller.hasBudget
          ? 'Perubahan pemasukan langsung memengaruhi saldo dan anggaran.'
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
          'Transaksi masuk ke periode ${controller.monthLabel}. Pos pengeluaran '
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
    this.openSavings,
  });

  final DashboardController controller;
  final bool wide;
  final VoidCallback onAddTransaction;
  final VoidCallback onEditBudget;
  final VoidCallback onOpenPlan;
  final VoidCallback? openSavings;

  @override
  Widget build(BuildContext context) {
    final Widget mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BalanceSection(
          controller: controller,
          onAddTransaction: onAddTransaction,
          onEditBudget: onEditBudget,
        ),
        if (controller.summary case final summary?)
          Padding(
              padding: const EdgeInsets.only(top: 14),
              child: ListTile(
                  tileColor: AppColors.primaryWash,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  leading: const Icon(Icons.savings_outlined),
                  title: Text(
                      'Tabungan • ${Formatters.currency(summary.savings)}'),
                  subtitle:
                      Text('Total uang ${Formatters.currency(summary.assets)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: openSavings)),
        if (controller.hasBudget) ...[
          const SizedBox(height: 18),
          AllocationsSection(controller: controller, onOpenPlan: onOpenPlan),
        ],
        const SizedBox(height: 18),
        TransactionsSection(
          controller: controller,
          onAdd: onAddTransaction,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        MonthSelector(
          month: controller.month,
          onPrevious:
              controller.isLoading.value ? null : controller.previousMonth,
          onNext: controller.isLoading.value ? null : controller.nextMonth,
        ),
        if (controller.errorMessage.value.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          _ErrorBanner(message: controller.errorMessage.value),
        ],
        const SizedBox(height: 12),
        if (wide && controller.hasBudget)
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
          if (controller.hasBudget) ...[
            const SizedBox(height: 24),
            LedgerSummary(controller: controller),
          ],
          const SizedBox(height: 20),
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
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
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
