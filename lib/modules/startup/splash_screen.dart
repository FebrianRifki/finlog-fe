import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:finlog_fe/core/theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const logo = AssetImage('assets/brand/finlog.png');

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: AppColors.primaryWash,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Balance the name below so the mark stays at native center.
                  const SizedBox(height: 48),
                  const Image(
                    image: logo,
                    width: 112,
                    height: 112,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    builder: (_, opacity, child) =>
                        Opacity(opacity: opacity, child: child),
                    child: const Text(
                      'FinLog',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        inherit: false,
                        fontFamily: 'Newsreader',
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        fontVariations: [FontVariation('wght', 700)],
                        letterSpacing: -1.6,
                        height: 1,
                        color: AppColors.primaryStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
