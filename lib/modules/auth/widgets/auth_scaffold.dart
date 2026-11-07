import 'package:flutter/material.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.description,
    required this.form,
    required this.footer,
  });

  final String title;
  final String description;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Expanded(flex: 5, child: _BrandPanel()),
                  Expanded(
                    flex: 4,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 40,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: _FormContent(
                            title: title,
                            description: description,
                            form: form,
                            footer: footer,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _BrandPanel(compact: true),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                    child: _FormContent(
                      title: title,
                      description: description,
                      form: form,
                      footer: footer,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FormContent extends StatelessWidget {
  const _FormContent({
    required this.title,
    required this.description,
    required this.form,
    required this.footer,
  });

  final String title;
  final String description;
  final Widget form;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          description,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 28),
        form,
        const SizedBox(height: 20),
        footer,
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: AppColors.primaryStrong,
      padding: EdgeInsets.fromLTRB(
        compact ? 20 : 48,
        compact ? 28 : 48,
        compact ? 20 : 48,
        compact ? 28 : 48,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            compact ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            'FinLog',
            style: textTheme.headlineMedium?.copyWith(
              color: AppColors.onPrimary,
              fontSize: compact ? 30 : 38,
            ),
          ),
          if (!compact) const Spacer(),
          Text(
            'Buku kas bulanan yang bisa dibaca sekilas.',
            style: textTheme.headlineLarge?.copyWith(
              color: AppColors.onPrimary,
              fontSize: compact ? 28 : 44,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Catat pemasukan, bagi ke pos, lalu lihat sisa uang yang benar-benar bebas.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.onPrimary.withOpacity(0.82),
              height: 1.6,
            ),
          ),
          if (!compact) ...<Widget>[
            Container(
              width: 72,
              height: 1,
              color: AppColors.onPrimary.withOpacity(0.35),
            ),
            const SizedBox(height: 18),
            Text(
              'Satu halaman untuk pemasukan, alokasi, dan pengeluaran.',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.onPrimary.withOpacity(0.72),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
