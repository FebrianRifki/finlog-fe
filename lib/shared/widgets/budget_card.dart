import 'package:flutter/material.dart';
import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/shared/widgets/amount_text.dart';
import 'package:finlog_fe/shared/widgets/lake_scene.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard(
      {super.key,
      required this.label,
      required this.value,
      required this.content,
      required this.onEdit});

  final String label;
  final int? value;
  final Widget content;
  final VoidCallback onEdit;

  static const muted = Color(0xffc0e7de);
  static const mint = Color(0xff91f3ce);
  static const peach = Color(0xffffb48a);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const base = AppColors.primaryStrong;
    final style = text.headlineLarge?.copyWith(
      color: (value ?? 0) < 0 ? peach : Colors.white,
      fontSize: value == null ? 24 : 34,
      letterSpacing: -1.1,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: base,
        child: Stack(children: [
          const Positioned(
            right: 0,
            top: 0,
            width: 210,
            height: 146,
            child: Stack(fit: StackFit.expand, children: [
              LakeScene(),
              DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x22073e3d), base],
                stops: [.24, .97],
              ))),
              DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                colors: [base, Color(0xc8073e3d), Color(0x00073e3d)],
                stops: [0, .45, .94],
              ))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Flexible(
                      child: Text(label,
                          style: text.titleSmall?.copyWith(color: muted))),
                  if (value != null)
                    IconButton(
                      tooltip: 'Atur pemasukan',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined,
                          size: 17, color: Colors.white),
                    )
                  else
                    const SizedBox(height: 48),
                ]),
                if (value != null)
                  Padding(
                      padding: const EdgeInsets.only(right: 30),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: AmountText(value!, style: style),
                      ))
                else
                  Text('Atur pemasukan', style: style),
                const SizedBox(height: 20),
                if (value != null)
                  content
                else ...[
                  Text(
                      'Isi jumlah pemasukan bulan ini untuk melihat sisa uang setelah belanja.',
                      style: text.bodyMedium?.copyWith(color: muted)),
                  const SizedBox(height: 18),
                  FilledButton(
                      onPressed: onEdit,
                      style: FilledButton.styleFrom(
                          backgroundColor: mint, foregroundColor: base),
                      child: const Text('Buat rencana')),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
