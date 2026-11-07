class LayoutBreakpoints {
  LayoutBreakpoints._();

  static const double compact = 680;
  static const double wide = 1040;
}

class Responsive {
  Responsive._();

  static const double contentMaxWidth = 1120;

  static bool isCompact(double width) => width < LayoutBreakpoints.compact;

  static bool isWide(double width) => width >= LayoutBreakpoints.wide;

  static double pagePadding(double width) {
    if (width < LayoutBreakpoints.compact) return 20;
    if (width < LayoutBreakpoints.wide) return 32;
    return 48;
  }
}
