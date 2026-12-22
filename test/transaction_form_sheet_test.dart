import 'package:finlog_fe/data/models/payloads.dart';
import 'package:finlog_fe/data/models/transaction_model.dart';
import 'package:finlog_fe/modules/dashboard/widgets/transaction_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('item totals and optional description are submitted together',
      (tester) async {
    CreateTransactionPayload? submitted;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
      child: TransactionFormSheet(
          month: DateTime(2024, 2),
          allocations: const [],
          onSubmit: (values) async {
            submitted = values;
          }),
    ))));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Belanja');
    await tester.enterText(fields.at(1), '9000');
    await tester.enterText(fields.at(3), 'Bekal');
    Future<void> tapLabel(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final add = find.text('Tambah rincian (opsional)');
    await tapLabel(add);
    await tapLabel(find.byTooltip('Hapus rincian'));
    expect(find.text('9.000'), findsOneWidget);
    await tapLabel(add);
    await tester.enterText(fields.at(4), 'Air');
    await tester.enterText(fields.at(5), '2');
    await tester.enterText(fields.at(6), '3000');
    await tapLabel(add);
    await tester.enterText(fields.at(7), 'Chips');
    await tester.enterText(fields.at(9), '7000');
    await tapLabel(find.text('Simpan transaksi'));
    expect(submitted?.amount, 13000);
    expect(submitted?.toJson()['description'], 'Bekal');
    expect(submitted?.items?.length, 2);
  });

  testWidgets('editing can clear the last item while keeping its amount',
      (tester) async {
    final initial = TransactionModel.fromJson({
      'id': 3,
      'name': 'Minimarket',
      'type': 'expense',
      'description': 'Bekal',
      'transaction_date': '2026-12-21',
      'amount': 6000,
      'items': [
        {'name': 'Air', 'quantity': 2, 'unit_price': 3000}
      ],
    });
    CreateTransactionPayload? submitted;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
      child: TransactionFormSheet(
          initial: initial,
          month: initial.date,
          allocations: const [],
          onSubmit: (values) async {
            submitted = values;
          }),
    ))));
    expect(find.text('Bekal'), findsOneWidget);
    expect(find.text('Air'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus rincian'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    expect(submitted?.amount, 6000);
    expect(submitted?.items, isNull);
    expect(submitted?.description, 'Bekal');
  });

  for (final pickDate in [false, true]) {
    final source = pickDate ? 'calendar' : 'default';
    testWidgets('displays the $source date in Indonesian and submits ISO',
        (tester) async {
      CreateTransactionPayload? submitted;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                builder: (_) => SingleChildScrollView(
                  child: TransactionFormSheet(
                    month: DateTime(2024, 2),
                    allocations: const [],
                    onSubmit: (payload) async {
                      submitted = payload;
                    },
                  ),
                ),
              ),
              child: const Text('Catat transaksi'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('Catat transaksi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Belanja');
      await tester.enterText(find.byType(TextFormField).at(1), '25000');
      if (pickDate) {
        await tester.tap(find.byTooltip('Pilih tanggal'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('29'));
        await tester.tap(find.text('Pilih'));
        await tester.pumpAndSettle();
      }

      expect(
          find.text(pickDate ? '29 Feb 2024' : '1 Feb 2024'), findsOneWidget);
      await tester.ensureVisible(find.text('Simpan transaksi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan transaksi'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Format Tanggal tidak valid'), findsNothing);
      expect(submitted?.toJson()['transaction_date'],
          pickDate ? '2024-02-29' : '2024-02-01');
      expect(find.byType(TransactionFormSheet), findsNothing);
    });
  }
}
