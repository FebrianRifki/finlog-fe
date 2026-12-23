import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dashboard/dashboard_controller.dart';
import 'dashboard/dashboard_view.dart';
import 'dashboard/transaction_history_view.dart';
import 'plan/plan_binding.dart';
import 'plan/plan_view.dart';
import 'savings/savings_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final dashboard = Get.find<DashboardController>();
  int index = 0;
  late DateTime lastMonth = dashboard.month;
  void select(int next) {
    if (next == index) return;
    if (index == 0) lastMonth = dashboard.month;
    if (next == 2) PlanBinding().dependencies();
    if (next == 0) dashboard.refreshAfterPlan(lastMonth);
    setState(() => index = next);
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) select(0);
      },
      child: Scaffold(
          body: IndexedStack(index: index == 0 ? 0 : 1, children: [
            DashboardView(
                openPlan: () => select(2), openSavings: () => select(3)),
            switch (index) {
              1 => TransactionHistoryView(controller: dashboard),
              2 => const PlanView(),
              3 => const SavingsView(),
              _ => const SizedBox.shrink(),
            }
          ]),
          bottomNavigationBar: NavigationBar(
              height: 68,
              selectedIndex: index,
              onDestinationSelected: select,
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined), label: 'Beranda'),
                NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    label: 'Transaksi'),
                NavigationDestination(
                    icon: Icon(Icons.pie_chart_outline), label: 'Anggaran'),
                NavigationDestination(
                    icon: Icon(Icons.savings_outlined), label: 'Tabungan'),
              ])));
}
