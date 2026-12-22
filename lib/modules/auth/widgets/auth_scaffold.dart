import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';
import 'package:finlog_fe/shared/widgets/lake_scene.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.description,
    required this.form,
    required this.footer,
    this.compact = false,
  });

  final String title;
  final String description;
  final Widget form;
  final Widget footer;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 416),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: text.headlineLarge?.copyWith(
                  fontSize: 28,
                  letterSpacing: -.9,
                )),
            const SizedBox(height: 8),
            Text(description,
                style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
            const SizedBox(height: 26),
            form,
            const SizedBox(height: 16),
            Center(child: footer),
          ],
        ),
      ),
    );
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.paperRaised,
        body: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final scene = Stack(
            fit: StackFit.expand,
            children: [
              const LakeScene(),
              Positioned(
                top: top + (wide ? 42 : 18),
                left: wide ? 44 : 24,
                child: Text('FinLog',
                    style: text.headlineLarge?.copyWith(
                      color: AppColors.primaryStrong,
                      fontFamily: 'Newsreader',
                      fontSize: wide ? 52 : 36,
                      letterSpacing: -1.6,
                    )),
              ),
            ],
          );
          if (wide) {
            return Row(children: [
              Expanded(flex: 5, child: scene),
              Expanded(
                  flex: 5,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(42, top + 32, 42, bottom + 32),
                    child: content,
                  )),
            ]);
          }

          final height = MediaQuery.sizeOf(context).height;
          final heroHeight =
              (height * (compact ? .24 : .34)).clamp(180.0, 340.0);
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Stack(
              children: [
                SizedBox(
                    height: heroHeight + 26,
                    width: double.infinity,
                    child: scene),
                Container(
                  margin: EdgeInsets.only(top: heroHeight),
                  decoration: const BoxDecoration(
                    color: AppColors.paperRaised,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  padding: EdgeInsets.fromLTRB(24, 30, 24, bottom + 20),
                  child: content,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
