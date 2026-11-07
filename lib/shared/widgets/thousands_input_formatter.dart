import 'package:flutter/services.dart';

import 'package:finlog_fe/core/utils/formatters.dart';

class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue();
    }

    final clipped = digits.length > 15 ? digits.substring(0, 15) : digits;
    final parsed = int.tryParse(clipped);
    if (parsed == null) return oldValue;

    final formatted = Formatters.decimal(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
